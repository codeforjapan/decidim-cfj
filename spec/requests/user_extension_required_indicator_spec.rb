# frozen_string_literal: true

require "rails_helper"

RSpec.describe "User extension required indicator" do
  include Devise::Test::IntegrationHelpers

  let(:organization) do
    create(:organization, available_locales: [:ja, :en], default_locale: :ja, available_authorizations: ["user_extension"])
  end
  let(:document) { Nokogiri::HTML(response.body) }
  let(:gender_label) { document.at_css("label[for$='user_extension_gender']") }
  let(:tooltip) { gender_label.at_css("[data-controller='tooltip']") }

  before { host! organization.host }

  context "with the registration form" do
    before { get "/ja/users/sign_up" }

    it "shows the indicator of the gender field with the tooltip controller" do
      expect(response).to have_http_status(:ok)
      expect(tooltip.at_css(".label-required .sr-only").text).to eq("必須項目")
      expect(tooltip["data-tooltip-tooltip-value"]).to include("必須項目")
      expect(document.css("[data-tooltip]")).to be_empty
    end
  end

  context "with the account form" do
    let(:user) { create(:user, :confirmed, organization:) }

    before do
      sign_in user, scope: :user
      get "/ja/account"
    end

    it "shows the indicator of the gender field with the tooltip controller" do
      expect(response).to have_http_status(:ok)
      expect(tooltip.at_css(".label-required .sr-only").text).to eq("必須項目")
      expect(tooltip["data-tooltip-tooltip-value"]).to include("必須項目")
      expect(document.css("[data-tooltip]")).to be_empty
    end
  end
end
