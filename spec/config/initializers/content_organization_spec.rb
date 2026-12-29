# frozen_string_literal: true

require "rails_helper"

describe "Content rendered outside a request" do
  let(:organization) { create(:organization) }
  let(:image_organization) { create(:organization) }
  let(:image) { create(:editor_image, organization: image_organization).file.blob }
  let(:process) { create(:participatory_process, organization:) }
  let(:proposal) { create(:proposal, component: create(:proposal_component, participatory_space: process)) }
  let(:meeting_component) { create(:meeting_component, participatory_space: process) }
  let(:content) { "See #{image.to_global_id}" }

  before do
    ActiveStorage::Current.url_options = { host: organization.host }
    DecidimCfjBlobRendererScope::Current.reset
  end

  after { ActiveStorage::Current.reset }

  context "with the body of a comment" do
    subject(:rendered) { comment.formatted_body }

    let(:comment) { create(:comment, commentable: create(:dummy_resource, component: create(:component, participatory_space: process)), body: { en: content }) }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the comment" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "with the body of a note of a proposal" do
    subject(:rendered) { create(:proposal_note, proposal:, body: content).formatted_body }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the content" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "with the title of the resource of an event" do
    subject(:rendered) { Decidim::Events::BaseEvent.new(resource: meeting, event_name: "decidim.events.test", user: create(:user, organization:)).resource_title }

    let(:meeting) { create(:meeting, :published, component: meeting_component, title: { en: content }) }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the content" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "with the fields of a resource that are indexed for the search" do
    subject(:rendered) { Decidim::Meetings::Meeting.search_resource_fields_mapper.mapped(meeting)[:i18n]["en"].values.join(" ") }

    let(:meeting) { create(:meeting, :published, component: meeting_component, description: { en: content }) }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the content" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "with the content of a presenter" do
    subject(:rendered) { Decidim::ResourcePresenter.new(proposal).plain_locales({ "en" => content }, false) }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the content" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "with content rendered by a helper" do
    subject(:rendered) { helper.decidim_rich_text(content) }

    let(:helper) do
      Class.new(ActionView::Base) do
        include Decidim::SanitizeHelper

        attr_accessor :current_organization
      end.new(ActionView::LookupContext.new([]), {}, nil)
    end

    before { helper.current_organization = organization }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the content" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "with the custom content of the mail that confirms a registration" do
    subject(:rendered) { Decidim::Meetings::MeetingPresenter.new(meeting).registration_email_custom_content }

    let(:meeting) { create(:meeting, :published, component: meeting_component, registration_email_custom_content: { en: content }) }

    it { is_expected.to include(image.to_global_id.to_s) }

    context "when the image belongs to the organization of the content" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end
  end

  context "when the request tells the organization" do
    subject(:rendered) { create(:proposal_note, proposal:, body: content).formatted_body }

    let(:image_organization) { organization }

    before { DecidimCfjBlobRendererScope::Current.organization = create(:organization) }

    after { DecidimCfjBlobRendererScope::Current.reset }

    it { is_expected.to include(image.to_global_id.to_s) }
  end
end
