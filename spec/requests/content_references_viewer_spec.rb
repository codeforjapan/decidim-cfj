# frozen_string_literal: true

require "rails_helper"

describe "References in content for the user of the request" do
  include Devise::Test::IntegrationHelpers

  let(:organization) { create(:organization) }
  let(:process) { create(:participatory_process, :published, organization:) }
  let(:component) { create(:proposal_component, :published, participatory_space: process) }
  let(:proposal) { create(:proposal, :published, component:, body: { en: "See #{referenced.to_global_id}" }) }
  let(:proposal_path) { "/#{organization.default_locale}/processes/#{process.slug}/f/#{component.id}/proposals/#{proposal.id}" }
  let(:restricted_process) { create(:participatory_process, :published, :restricted, organization:) }
  let(:restricted_component) { create(:proposal_component, :published, participatory_space: restricted_process) }
  let(:referenced) { create(:proposal, :published, component: restricted_component, title: { en: "The restricted title" }) }
  let(:member) { create(:user, :confirmed, organization:) }

  before do
    create(:member, user: member, participatory_space: restricted_process)
    host! organization.host
  end

  it "does not show a proposal of a restricted space to a visitor" do
    get proposal_path

    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("The restricted title")
  end

  it "shows a proposal of a restricted space to a member of the space" do
    sign_in member, scope: :user
    get proposal_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("The restricted title")
    expect(RequestStore.store[:current_user]).to be_nil
  end
end
