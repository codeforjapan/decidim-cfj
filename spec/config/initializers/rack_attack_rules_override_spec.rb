# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Rack::Attack rules override" do
  let(:rules) { DecidimCfjRackAttackRules }
  let(:configuration) { Rack::Attack::Configuration.new }
  let(:viewer_address) { nil }
  let(:headers) { viewer_address ? { "HTTP_CLOUDFRONT_VIEWER_ADDRESS" => viewer_address } : {} }

  def build_request(path, method: "GET", params: {}, input: nil, content_type: nil)
    rack_env = { "REMOTE_ADDR" => "130.176.0.1", "CONTENT_TYPE" => content_type }.compact.merge(headers)
    options = input ? { input: } : { params: }
    Rack::Attack::Request.new(Rack::MockRequest.env_for(path, method:, **options, **rack_env))
  end

  def json_request(path, body)
    build_request(path, method: "POST", input: body, content_type: "application/json")
  end

  def discriminator(name, request)
    configuration.throttles.fetch(name).block.call(request)
  end

  before { rules.register!(configuration) }

  describe ".client_ip" do
    subject { rules.client_ip(build_request("/ja")) }

    context "with an IPv4 viewer address" do
      let(:viewer_address) { "198.51.100.10:46532" }

      it { is_expected.to eq("198.51.100.10") }
    end

    context "with an IPv6 viewer address" do
      let(:viewer_address) { "2001:db8:0:1:2:3:4:5:46532" }

      it { is_expected.to eq("2001:db8:0:1::") }
    end

    context "with a bracketed IPv6 viewer address" do
      let(:viewer_address) { "[2001:db8::1]:46532" }

      it { is_expected.to eq("2001:db8::") }
    end

    context "with an IPv4-mapped IPv6 viewer address" do
      let(:viewer_address) { "::ffff:198.51.100.10:46532" }

      it { is_expected.to eq("::ffff:198.51.100.10") }
    end

    context "without the header" do
      it { is_expected.to eq("130.176.0.1") }
    end

    context "with a malformed header" do
      let(:viewer_address) { "not-an-ip" }

      it { is_expected.to eq("130.176.0.1") }
    end
  end

  describe "requests by ip" do
    let(:viewer_address) { "198.51.100.10:46532" }

    it "counts the viewer instead of the CloudFront edge" do
      expect(discriminator("requests by ip", build_request("/favicon.ico"))).to eq("198.51.100.10")
    end

    it "keeps the limit configured in Decidim" do
      throttle = configuration.throttles.fetch("requests by ip")
      expect([throttle.limit, throttle.period]).to eq([Decidim.throttling_max_requests, Decidim.throttling_period])
    end
  end

  describe "limit logins per email" do
    let(:params) { { user: { email: " User@Example.org ", password: "x" } } }

    %w(/users/sign_in /ja/users/sign_in /en/users/sign_in.json).each do |path|
      it "counts POST #{path} by email" do
        expect(discriminator("limit logins per email", build_request(path, method: "POST", params:))).to eq("user@example.org")
      end
    end

    it "ignores other paths and methods" do
      expect(discriminator("limit logins per email", build_request("/ja/users/sign_up", method: "POST", params:))).to be_nil
      expect(discriminator("limit logins per email", build_request("/ja/users/sign_in", params:))).to be_nil
    end

    context "with the viewer address" do
      let(:viewer_address) { "198.51.100.10:46532" }

      it "counts a request without an email by viewer" do
        expect(discriminator("limit logins per email", build_request("/ja/users/sign_in", method: "POST", params: { user: "x" }))).to eq("198.51.100.10")
      end

      it "counts a JSON body by email and leaves it readable" do
        request = json_request("/ja/users/sign_in", { user: { email: "User@Example.org" } }.to_json)
        expect(discriminator("limit logins per email", request)).to eq("user@example.org")
        expect(request.body.read).to include("User@Example.org")
      end

      it "counts an unreadable JSON body by viewer" do
        expect(discriminator("limit logins per email", json_request("/ja/users/sign_in", "{"))).to eq("198.51.100.10")
        oversized = { user: { email: "user@example.org", pad: "x" * DecidimCfjRackAttackRules::MAX_JSON_BODY_BYTES } }.to_json
        expect(discriminator("limit logins per email", json_request("/ja/users/sign_in", oversized))).to eq("198.51.100.10")
      end

      it "counts a malformed form body by viewer instead of raising" do
        request = build_request("/ja/users/sign_in", method: "POST", input: "user[email]=a&user[email][x]=b",
                                                     content_type: "application/x-www-form-urlencoded")
        expect(discriminator("limit logins per email", request)).to eq("198.51.100.10")
      end
    end
  end

  describe "limit password recovery attempts per email" do
    it "counts POST to the locale-prefixed path by email" do
      request = build_request("/ja/users/password", method: "POST", params: { user: { email: "user@example.org" } })
      expect(discriminator("limit password recovery attempts per email", request)).to eq("user@example.org")
    end
  end

  describe "verification throttles" do
    let(:viewer_address) { "198.51.100.10:46532" }

    it "counts SMS confirmations by viewer" do
      expect(discriminator("limit sms verification attempts per ip", build_request("/ja/sms/authorizations", method: "PUT"))).to eq("198.51.100.10")
      expect(discriminator("limit sms verification attempts per ip", build_request("/ja/sms/authorizations"))).to be_nil
    end

    it "counts postal letter confirmations by viewer" do
      expect(discriminator("limit postal letter verification attempts per ip", build_request("/postal_letter/authorizations", method: "PATCH"))).to eq("198.51.100.10")
    end
  end
end
