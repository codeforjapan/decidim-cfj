# frozen_string_literal: true

# content_security_policies_extra の * を外す前に、外した後の CSP を
# Content-Security-Policy-Report-Only で出し、ブラウザからの違反の報告をログに残す。
# 何もブロックしない。* を外すときは、ADDITIONS を decidim.rb に移してこのファイルを消す。
module DecidimCfjCspReportOnly
  REPORT_PATH = "/csp-violation-reports"
  MAX_BODY = 16.kilobytes
  MAX_VALUE = 300

  bucket = ENV.fetch("AWS_BUCKET_NAME", nil)

  ADDITIONS = {
    "script-src" => %w(www.googletagmanager.com cdnjs.cloudflare.com),
    "style-src" => %w(fonts.googleapis.com),
    "font-src" => %w(fonts.gstatic.com),
    "img-src" => %w(https:),
    "media-src" => %w(https:),
    "connect-src" => [
      "*.google-analytics.com", "*.analytics.google.com", "www.googletagmanager.com", "bam.nr-data.net",
      ("https://#{bucket}.s3.ap-northeast-1.amazonaws.com" if bucket.present?)
    ].compact,
    "frame-ancestors" => ["'self'"],
    "base-uri" => ["'self'"],
    "object-src" => ["'none'"],
    "report-uri" => [REPORT_PATH]
  }.freeze

  def self.report_only_policy(policy)
    directives = policy.split(";").filter_map do |directive|
      name, *values = directive.split
      [name, values - ["*"]] if name
    end.to_h

    ADDITIONS.each { |name, values| directives[name] = (directives.fetch(name, []) + values).uniq }
    directives.map { |name, values| [name, *values].join(" ") }.join("; ")
  end

  def self.log_report(body)
    report = JSON.parse(body)["csp-report"]
    return unless report.is_a?(Hash)

    fields = {
      document: report["document-uri"],
      directive: report["effective-directive"] || report["violated-directive"],
      blocked: report["blocked-uri"],
      source: report["source-file"],
      line: report["line-number"]
    }.transform_values { |value| clean(value) }.compact

    Rails.logger.info("[CSP-REPORT] #{fields.to_json}")
  rescue JSON::ParserError
    nil
  end

  # トークンなどが入らないように、URL のクエリとフラグメントを落とす。
  def self.clean(value)
    return if value.blank?

    value.to_s.split(/[?#]/, 2).first.truncate(MAX_VALUE)
  end

  class Middleware
    def initialize(app)
      @app = app
    end

    def call(env)
      return receive_report(env) if env["PATH_INFO"] == REPORT_PATH

      status, headers, body = @app.call(env)
      policy = headers["content-security-policy"]
      headers["content-security-policy-report-only"] = DecidimCfjCspReportOnly.report_only_policy(policy) if policy.present?
      [status, headers, body]
    end

    private

    def receive_report(env)
      return [405, { "content-type" => "text/plain" }, ["Method Not Allowed"]] unless env["REQUEST_METHOD"] == "POST"

      body = env["rack.input"]&.read(MAX_BODY)
      DecidimCfjCspReportOnly.log_report(body) if body.present?
      [204, {}, []]
    end
  end
end

Rails.application.config.middleware.use DecidimCfjCspReportOnly::Middleware
