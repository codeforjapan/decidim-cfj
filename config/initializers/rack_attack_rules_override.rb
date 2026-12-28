# frozen_string_literal: true

# decidim-core の Rack::Attack のルールを同じ名前で上書きする。
# - IP で数えるルールは、request.ip（CloudFront のエッジの IP）ではなく CloudFront-Viewer-Address の IP で数える。
#   ALB は CloudFront を通らないリクエストを拒否する。IPv6 は /64 ごとにまとめる
# - メールごとの制限を、0.32 でロケール付きになったパスと JSON の本文にも効かせる（本家 develop の #17933 と同じ）
# - CSP の違反の報告は、画面の閲覧の回数に数えず、別の回数で制限する
require "ipaddr"

module DecidimCfjRackAttackRules
  SIGN_IN_PATH = %r{\A(/[^/]+)*/users/sign_in(\.[^/]+)?\z}
  PASSWORD_PATH = %r{\A(/[^/]+)*/users/password(\.[^/]+)?\z}
  SMS_PATH = %r{\A(/[^/]+)*/sms/authorizations(\.[^/]+)?\z}
  POSTAL_LETTER_PATH = %r{\A(/[^/]+)*/postal_letter/authorizations(\.[^/]+)?\z}
  JSON_MEDIA_TYPES = %w(application/json text/x-json application/jsonrequest application/problem+json).freeze
  MAX_JSON_BODY_BYTES = 4 * 1024 * 1024

  def self.client_ip(request)
    address = request.get_header("HTTP_CLOUDFRONT_VIEWER_ADDRESS").to_s
    ip = IPAddr.new(address.delete_prefix("[").sub(/\]?:\d+\z/, ""))
    (ip.ipv6? && !ip.ipv4_mapped? ? ip.mask(64) : ip).to_s
  rescue IPAddr::InvalidAddressError, IPAddr::AddressFamilyError
    request.ip
  end

  # メールが読めない本文は IP で数える
  def self.email(request, path)
    return unless request.post? && request.path.match?(path)

    email = submitted_email(request)
    return client_ip(request) unless email&.valid_encoding?

    email.strip.downcase.presence || client_ip(request)
  rescue Rack::Utils::InvalidParameterError, Rack::Utils::ParameterTypeError, Rack::QueryParser::ParamsTooDeepError,
         Rack::Multipart::Error, EOFError
    client_ip(request)
  end

  # JSON の本文に user が無ければ、フォームと同じくクエリ文字列も見る
  def self.submitted_email(request)
    user = (json_user(request) if json_media_type?(request)) || request.params["user"]
    user["email"].to_s if user.is_a?(Hash)
  end

  def self.json_media_type?(request)
    JSON_MEDIA_TYPES.include?(request.media_type.to_s.downcase)
  end

  def self.json_user(request)
    body = request.body
    return unless body

    json = body.read(MAX_JSON_BODY_BYTES + 1)
    if body.respond_to?(:rewind)
      body.rewind
    else
      request.env["rack.input"] = StringIO.new(json.to_s.b)
    end
    return if json.nil? || json.bytesize > MAX_JSON_BODY_BYTES

    parsed = JSON.parse(json)
    parsed["user"] if parsed.is_a?(Hash)
  rescue JSON::ParserError
    nil
  end

  def self.register!(configuration = Rack::Attack.configuration)
    configuration.throttle("requests by ip", limit: Decidim.throttling_max_requests, period: Decidim.throttling_period) do |request|
      client_ip(request) unless request.path == DecidimCfjCspReportOnly::REPORT_PATH
    end

    configuration.throttle("limit csp reports per ip", limit: 30, period: 60.seconds) do |request|
      client_ip(request) if request.path == DecidimCfjCspReportOnly::REPORT_PATH
    end

    configuration.throttle("limit logins per email", limit: 5, period: 60.seconds) do |request|
      email(request, SIGN_IN_PATH)
    end

    configuration.throttle("limit password recovery attempts per email", limit: 5, period: 60.seconds) do |request|
      email(request, PASSWORD_PATH)
    end

    configuration.throttle("limit sms verification attempts per ip", limit: 10, period: 60.seconds) do |request|
      client_ip(request) if (request.put? || request.patch?) && request.path.match?(SMS_PATH)
    end

    configuration.throttle("limit postal letter verification attempts per ip", limit: 10, period: 60.seconds) do |request|
      client_ip(request) if (request.put? || request.patch?) && request.path.match?(POSTAL_LETTER_PATH)
    end
  end
end

ActiveSupport::Reloader.to_prepare { DecidimCfjRackAttackRules.register! } if Rails.env.production?
