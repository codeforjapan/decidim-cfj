# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Rack::Attack rules override" do
  subject(:discriminator) { configuration.throttles.fetch(throttle_name).block.call(request) }

  let(:configuration) { Rack::Attack::Configuration.new }
  let(:throttle_name) { "requests by ip" }
  let(:viewer_address) { "198.51.100.10:46532" }
  let(:path) { "/ja" }
  let(:http_method) { "GET" }
  let(:params) { {} }
  let(:input) { nil }
  let(:content_type) { nil }
  let(:rack_env) do
    { "REMOTE_ADDR" => "130.176.0.1", "HTTP_CLOUDFRONT_VIEWER_ADDRESS" => viewer_address, "CONTENT_TYPE" => content_type }.compact
  end
  let(:body_options) { input ? { input: } : { params: } }
  let(:request) { Rack::Attack::Request.new(Rack::MockRequest.env_for(path, method: http_method, **body_options, **rack_env)) }

  before { DecidimCfjRackAttackRules.register!(configuration) }

  describe "client IP" do
    subject { DecidimCfjRackAttackRules.client_ip(request) }

    it { is_expected.to eq("198.51.100.10") }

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
      let(:viewer_address) { nil }

      it { is_expected.to eq("130.176.0.1") }
    end

    context "with a malformed header" do
      let(:viewer_address) { "not-an-ip" }

      it { is_expected.to eq("130.176.0.1") }
    end
  end

  describe "requests by ip" do
    let(:path) { "/favicon.ico" }

    it { is_expected.to eq("198.51.100.10") }

    it "keeps the limit configured in Decidim" do
      throttle = configuration.throttles.fetch(throttle_name)
      expect([throttle.limit, throttle.period]).to eq([Decidim.throttling_max_requests, Decidim.throttling_period])
    end

    context "with a CSP report" do
      let(:path) { "/csp-violation-reports" }
      let(:http_method) { "POST" }

      it { is_expected.to be_nil }
    end
  end

  describe "limit csp reports per ip" do
    let(:throttle_name) { "limit csp reports per ip" }
    let(:path) { "/csp-violation-reports" }
    let(:http_method) { "POST" }

    it { is_expected.to eq("198.51.100.10") }

    it "allows 30 reports a minute" do
      throttle = configuration.throttles.fetch(throttle_name)
      expect([throttle.limit, throttle.period]).to eq([30, 60])
    end

    context "with another path" do
      let(:path) { "/ja" }

      it { is_expected.to be_nil }
    end
  end

  describe "limit logins per email" do
    let(:throttle_name) { "limit logins per email" }
    let(:http_method) { "POST" }
    let(:path) { "/ja/users/sign_in" }
    let(:params) { { user: { email: " User@Example.org ", password: "x" } } }

    it { is_expected.to eq("user@example.org") }

    context "without a locale" do
      let(:path) { "/users/sign_in" }

      it { is_expected.to eq("user@example.org") }
    end

    context "with a format" do
      let(:path) { "/en/users/sign_in.json" }

      it { is_expected.to eq("user@example.org") }
    end

    context "with another path" do
      let(:path) { "/ja/users/sign_up" }

      it { is_expected.to be_nil }
    end

    context "with GET" do
      let(:http_method) { "GET" }

      it { is_expected.to be_nil }
    end

    context "without user params" do
      let(:params) { { user: "x" } }

      it { is_expected.to eq("198.51.100.10") }
    end

    context "with an email that is not valid UTF-8" do
      let(:input) { "user[email]=%ff%fe" }
      let(:content_type) { "application/x-www-form-urlencoded" }

      it { is_expected.to eq("198.51.100.10") }
    end

    context "with a malformed form body" do
      let(:input) { "user[email]=a&user[email][x]=b" }
      let(:content_type) { "application/x-www-form-urlencoded" }

      it { is_expected.to eq("198.51.100.10") }
    end

    context "with a JSON body" do
      let(:content_type) { "application/json" }
      let(:input) { { user: { email: "User@Example.org" } }.to_json }

      it { is_expected.to eq("user@example.org") }

      it "leaves the body readable" do
        discriminator
        expect(request.body.read).to include("User@Example.org")
      end
    end

    context "with a JSON body without user and the email in the query string" do
      let(:content_type) { "application/json" }
      let(:path) { "/ja/users/sign_in?user%5Bemail%5D=User@Example.org" }
      let(:input) { "{}" }

      it { is_expected.to eq("user@example.org") }
    end

    context "with a JSON email that is not valid UTF-8" do
      let(:content_type) { "application/json" }
      let(:input) { '{"user":{"email":"\udcff"}}' }

      it { is_expected.to eq("198.51.100.10") }
    end

    context "with a malformed JSON body" do
      let(:content_type) { "application/json" }
      let(:input) { "{" }

      it { is_expected.to eq("198.51.100.10") }
    end

    context "with an oversized JSON body" do
      let(:content_type) { "application/json" }
      let(:input) { { user: { email: "user@example.org", pad: "x" * DecidimCfjRackAttackRules::MAX_JSON_BODY_BYTES } }.to_json }

      it { is_expected.to eq("198.51.100.10") }
    end
  end

  describe "limit password recovery attempts per email" do
    let(:throttle_name) { "limit password recovery attempts per email" }
    let(:http_method) { "POST" }
    let(:path) { "/ja/users/password" }
    let(:params) { { user: { email: "user@example.org" } } }

    it { is_expected.to eq("user@example.org") }
  end

  describe "limit sms verification attempts per ip" do
    let(:throttle_name) { "limit sms verification attempts per ip" }
    let(:path) { "/ja/sms/authorizations" }
    let(:http_method) { "PUT" }

    it { is_expected.to eq("198.51.100.10") }

    context "with GET" do
      let(:http_method) { "GET" }

      it { is_expected.to be_nil }
    end
  end

  describe "limit postal letter verification attempts per ip" do
    let(:throttle_name) { "limit postal letter verification attempts per ip" }
    let(:path) { "/postal_letter/authorizations" }
    let(:http_method) { "PATCH" }

    it { is_expected.to eq("198.51.100.10") }
  end
end
