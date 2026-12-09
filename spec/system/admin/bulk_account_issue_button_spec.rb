# frozen_string_literal: true

require "rails_helper"

describe "Bulk account issue button", js: true do
  let(:organization) { create(:organization, tos_version: Time.current, available_locales: [:en], default_locale: :en) }
  let!(:assembly) do
    create(:assembly, organization:, slug: "a-high", access_mode: :restricted, has_members: true)
  end
  let(:admin_user) { create(:user, :admin, :confirmed, organization:) }
  let(:issued_users) { Decidim::User.where(organization:).where("nickname LIKE ?", "a-high-%") }
  # Holds the issue until the example lets it go, to look at the button while the request runs.
  let(:gate) { Queue.new }

  before do
    Decidim::BulkUserImportSetting.create!(organization:, email_domain: "example.test", enabled: true)
    original_issue = Decidim::BulkSpaceAccountIssuer.instance_method(:issue)
    allow_any_instance_of(Decidim::BulkSpaceAccountIssuer).to receive(:issue) do |issuer, *args| # rubocop:disable RSpec/AnyInstance
      gate.pop(timeout: 10)
      original_issue.bind_call(issuer, *args)
    end

    switch_to_host(organization.host)
    login_as admin_user, scope: :user
    visit decidim_admin_assemblies.new_assembly_bulk_account_issue_path(assembly, locale: :en)
    fill_in "Participants", with: 2
  end

  it "disables the button while issuing and enables it again once the CSV is sent" do
    click_on "Issue accounts"

    expect(page).to have_button("Issuing…", disabled: true)

    gate << :go

    expect(page).to have_button("Issue accounts", disabled: false, wait: 10)
    expect(issued_users.count).to eq(2)
  end
end
