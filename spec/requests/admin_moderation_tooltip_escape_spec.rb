# frozen_string_literal: true

require "rails_helper"
require "decidim/comments/test/factories"

# 本家 decidim/decidim#18350 の system spec をリクエストで確かめる形にしたもの。
RSpec.describe "Admin moderations tooltip escape" do
  include Devise::Test::IntegrationHelpers

  let(:organization) { create(:organization) }
  let(:admin) { create(:user, :admin, :confirmed, organization:) }
  let(:process) { create(:participatory_process, :published, organization:) }
  let(:component) { create(:proposal_component, :published, participatory_space: process) }
  let(:commentable) { create(:proposal, :published, component:) }
  let!(:comment) { create(:comment, commentable:, body: { en: "&lt;img src=x onerror=alert(1)&gt;" }) }
  let!(:moderation) { create(:moderation, reportable: comment, report_count: 1, reported_content: comment.reported_searchable_content_text) }
  let!(:report) { create(:report, moderation:) }

  before do
    host! organization.host
    sign_in admin
  end

  it "keeps the reported content as text in the tooltip" do
    get "/#{organization.default_locale}/admin/moderations"

    expect(response).to have_http_status(:ok)
    values = Nokogiri::HTML(response.body).css("[data-tooltip-tooltip-value]").map { |node| node["data-tooltip-tooltip-value"] }
    expect(values.join).to include("&lt;img src=x onerror=alert(1)&gt;")
    expect(values.map { |value| Nokogiri::HTML.fragment(value).css("img").size }.sum).to eq(0)
  end
end
