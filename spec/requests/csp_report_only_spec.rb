# frozen_string_literal: true

require "rails_helper"

# config/initializers/csp_report_only.rb
RSpec.describe "Content-Security-Policy-Report-Only" do
  let(:organization) { create(:organization, content_security_policy: { "frame-src" => "embed.example.org" }) }
  let(:decidim_routes) { Decidim::Core::Engine.routes.url_helpers }

  before { host! organization.host }

  def directives(header)
    header.split(";").to_h do |directive|
      name, *values = directive.split
      [name, values]
    end
  end

  describe "the header" do
    it "is the enforced policy without * and with the additions" do
      get decidim_routes.root_path

      enforced = directives(response.headers["Content-Security-Policy"])
      report_only = directives(response.headers["Content-Security-Policy-Report-Only"])

      expect(enforced["script-src"]).to include("*")
      expect(report_only.values.flatten).not_to include("*")
      expect(report_only["script-src"]).to include("'self'", "'unsafe-inline'", "www.googletagmanager.com")
      expect(report_only["style-src"]).to include("fonts.googleapis.com")
      expect(report_only["font-src"]).to include("fonts.gstatic.com")
      expect(report_only["img-src"]).to include("https:", "data:")
      expect(report_only["frame-src"]).to include("embed.example.org", "www.youtube-nocookie.com")
      expect(report_only["frame-ancestors"]).to eq(["'self'"])
      expect(report_only["object-src"]).to eq(["'none'"])
      expect(report_only["report-uri"]).to eq(["/csp-violation-reports"])
    end

    it "is added to the Devise pages" do
      get decidim_routes.new_user_session_path

      expect(response.headers["Content-Security-Policy-Report-Only"]).to include("frame-ancestors 'self'")
    end

    it "is added outside ShowExceptions, so that the error pages also get it" do
      stack = Rails.application.middleware.map(&:klass)

      expect(stack.index(DecidimCfjCspReportOnly::HeaderMiddleware)).to be < stack.index(ActionDispatch::ShowExceptions)
      expect(stack.index(DecidimCfjCspReportOnly::ReportMiddleware)).to be > stack.index(Rack::Attack)
    end

    it "is not added when there is no enforced policy" do
      get "/"

      expect(response).to have_http_status(:redirect)
      expect(response.headers["Content-Security-Policy"]).to be_nil
      expect(response.headers["Content-Security-Policy-Report-Only"]).to be_nil
    end
  end

  describe "the reports" do
    let(:report) do
      {
        "csp-report" => {
          "document-uri" => "https://#{organization.host}/ja/users/password/edit?reset_password_token=secret",
          "effective-directive" => "script-src-elem",
          "blocked-uri" => "https://tracker.example.com/tag.js?id=1",
          "source-file" => "https://#{organization.host}/ja/",
          "line-number" => 12
        }
      }
    end

    it "logs the report without the query" do
      allow(Rails.logger).to receive(:info)

      post "/csp-violation-reports", params: report.to_json, headers: { "CONTENT_TYPE" => "application/csp-report" }

      logged = {
        document: "https://#{organization.host}/ja/users/password/edit",
        directive: "script-src-elem",
        blocked: "https://tracker.example.com/tag.js",
        source: "https://#{organization.host}/ja/",
        line: "12"
      }
      expect(response).to have_http_status(:no_content)
      expect(Rails.logger).to have_received(:info).with("[CSP-REPORT] #{logged.to_json}")
    end

    ["not json", "[]", "null", "123", %([{"type":"csp-violation","body":{}}])].each do |body|
      it "ignores #{body.inspect}" do
        allow(Rails.logger).to receive(:info)

        post "/csp-violation-reports", params: body, headers: { "CONTENT_TYPE" => "application/csp-report" }

        expect(response).to have_http_status(:no_content)
        expect(Rails.logger).not_to have_received(:info).with(/CSP-REPORT/)
      end
    end

    it "logs a report that is not valid UTF-8" do
      allow(Rails.logger).to receive(:info)
      body = %({"csp-report":{"blocked-uri":"https://example.com/\xFF?x","effective-directive":"img-src"}}).b

      post "/csp-violation-reports", params: body, headers: { "CONTENT_TYPE" => "application/csp-report" }

      expect(response).to have_http_status(:no_content)
      expect(Rails.logger).to have_received(:info).with(%([CSP-REPORT] {"directive":"img-src","blocked":"https://example.com/�"}))
    end

    it "rejects other methods" do
      get "/csp-violation-reports"

      expect(response).to have_http_status(:method_not_allowed)
    end
  end
end
