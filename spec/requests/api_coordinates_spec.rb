# frozen_string_literal: true

require "rails_helper"

RSpec.describe "GraphQL coordinates" do
  let(:organization) { create(:organization) }
  let(:participatory_process) { create(:participatory_process, :published, organization:) }
  let(:component) { create(:proposal_component, :published, participatory_space: participatory_process) }
  let!(:proposal) { create(:proposal, :published, component:, latitude: 35.68, longitude: 139.76) }
  let!(:nan_proposal) { create(:proposal, :published, component:) }
  let!(:infinite_proposal) { create(:proposal, :published, component:) }
  let(:api_scopes) { Doorkeeper::OAuth::Scopes.from_string("api:read") }

  let(:query) do
    %({ component(id: "#{component.id}") { ... on Proposals { proposals { edges { node { id coordinates { latitude longitude } } } } } } })
  end

  before do
    # rubocop:disable Rails/SkipsModelValidations
    nan_proposal.update_columns(latitude: Float::NAN, longitude: Float::NAN)
    infinite_proposal.update_columns(latitude: 35.68, longitude: Float::INFINITY)
    # rubocop:enable Rails/SkipsModelValidations
  end

  def execute
    Decidim::Api::Schema.execute(
      query,
      context: { current_organization: organization, current_user: nil, scopes: api_scopes }
    ).to_h
  end

  def coordinates_by_id(result)
    result.dig("data", "component", "proposals", "edges").to_h { |edge| [edge["node"]["id"].to_i, edge["node"]["coordinates"]] }
  end

  it "returns null coordinates for proposals with non-finite coordinates" do
    result = execute

    expect(result["errors"]).to be_nil
    expect(coordinates_by_id(result)).to eq(
      proposal.id => { "latitude" => 35.68, "longitude" => 139.76 },
      nan_proposal.id => nil,
      infinite_proposal.id => nil
    )
  end
end
