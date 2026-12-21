# frozen_string_literal: true

require "rails_helper"

describe "References in content" do
  subject(:rendered) { Decidim::ContentProcessor.render_without_format(content, links: false) }

  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let(:process_organization) { organization }
  let(:process) { create(:participatory_process, organization: process_organization) }
  let(:viewer) { nil }
  let(:member) { create(:user, :confirmed, organization:) }
  let(:pdf) { Decidim::Dev.test_file("Exampledocument.pdf", "application/pdf") }

  before do
    ActiveStorage::Current.url_options = { host: organization.host }
    DecidimCfjBlobRendererScope::Current.organization = organization
    RequestStore.store[:current_user] = viewer
  end

  after do
    DecidimCfjBlobRendererScope::Current.reset
    RequestStore.store[:current_user] = nil
    ActiveStorage::Current.reset
  end

  describe "to a proposal" do
    let(:content) { "See #{proposal.to_global_id}" }
    let(:component) { create(:proposal_component, participatory_space: process) }
    let(:proposal) { create(:proposal, component:, title: { en: "The title" }) }

    it { is_expected.to include("The title") }

    context "when it belongs to another organization" do
      let(:process_organization) { other_organization }

      it { is_expected.to eq("See ") }
    end

    context "when it is a draft" do
      let(:proposal) { create(:proposal, :draft, component:, title: { en: "The title" }) }

      it { is_expected.to eq("See ") }
    end

    context "when it is hidden" do
      let(:proposal) { create(:proposal, :hidden, component:, title: { en: "The title" }) }

      it { is_expected.to eq("See ") }
    end

    context "when its component is not published" do
      let(:component) { create(:proposal_component, :unpublished, participatory_space: process) }

      it { is_expected.to eq("See ") }
    end

    context "when its space is not published" do
      let(:process) { create(:participatory_process, :unpublished, organization:) }

      it { is_expected.to eq("See ") }
    end

    context "when its space is restricted" do
      let(:process) { create(:participatory_process, :restricted, organization:) }

      it { is_expected.to eq("See ") }

      context "with a member of the space" do
        let(:viewer) { member }

        before { create(:member, user: member, participatory_space: process) }

        it { is_expected.to include("The title") }
      end
    end

    context "when it is in an attribute" do
      let(:content) { %(<a href="#{proposal.to_global_id}">link</a>) }

      it { is_expected.to include(%(/proposals/#{proposal.id})) }

      context "when the proposal is a draft" do
        let(:proposal) { create(:proposal, :draft, component:, title: { en: "The title" }) }

        it { is_expected.to match(%r{\A<a href=""[^>]*>link</a>\z}) }
      end
    end

    context "when it is shown as plain text" do
      subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(plain: true) }

      it { is_expected.to include("The title") }

      context "when the proposal is a draft" do
        let(:proposal) { create(:proposal, :draft, component:, title: { en: "The title" }) }

        it { is_expected.to eq("See ") }
      end
    end

    context "when it is rendered for the editor" do
      subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(editor: true) }

      it { is_expected.to include(%(data-label="The title")) }

      context "when the proposal is a draft" do
        let(:proposal) { create(:proposal, :draft, component:, title: { en: "The title" }) }

        it "keeps the reference without the title" do
          expect(rendered).to eq(%(See <span data-type="mentionResource" data-id="#{proposal.to_global_id}" data-label=""></span>))
        end
      end

      context "when the proposal belongs to another organization" do
        let(:process_organization) { other_organization }

        it { is_expected.to eq("See ") }
      end
    end
  end

  describe "to a meeting" do
    let(:content) { "See #{meeting.to_global_id}" }
    let(:component) { create(:meeting_component, participatory_space: process) }
    let(:meeting) { create(:meeting, :published, component:, title: { en: "The title" }) }

    it { is_expected.to include("The title") }

    context "when it belongs to another organization" do
      let(:process_organization) { other_organization }

      it { is_expected.to eq("See ") }
    end

    context "when it is not published" do
      let(:meeting) { create(:meeting, component:, title: { en: "The title" }) }

      it { is_expected.to eq("See ") }
    end

    context "when it is private" do
      let(:meeting) { create(:meeting, :published, component:, title: { en: "The title" }, private_meeting: true, transparent: false) }

      it { is_expected.to eq("See ") }

      context "with a user registered in the meeting" do
        let(:viewer) { member }

        before { create(:registration, meeting:, user: member) }

        it { is_expected.to include("The title") }
      end
    end
  end

  describe "to a user" do
    let(:content) { "Hi #{user.to_global_id}" }
    let(:user) { create(:user, :confirmed, organization: user_organization, nickname: "the_nickname") }
    let(:user_organization) { organization }

    it { is_expected.to include("@the_nickname") }

    context "when the user belongs to another organization" do
      let(:user_organization) { other_organization }

      it { is_expected.to eq("Hi ") }
    end

    context "when the user is deleted" do
      let(:user) { create(:user, :confirmed, :deleted, organization:) }

      it { is_expected.to eq("Hi ") }
    end

    context "when the user is blocked" do
      let(:user) { create(:user, :confirmed, :blocked, organization:, nickname: "the_nickname") }

      it { is_expected.to eq("Hi ") }
    end

    context "when it is shown as plain text" do
      subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(plain: true) }

      it { is_expected.to eq("Hi @the_nickname") }

      context "when the user belongs to another organization" do
        let(:user_organization) { other_organization }

        it { is_expected.to eq("Hi ") }
      end
    end

    context "when it is rendered for the editor" do
      subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(editor: true) }

      it { is_expected.to include(%(data-label="@the_nickname")) }

      context "when the user is blocked" do
        let(:user) { create(:user, :confirmed, :blocked, organization:, nickname: "the_nickname") }

        it "keeps the reference without the nickname" do
          expect(rendered).to eq(%(Hi <span data-type="mention" data-id="#{user.to_global_id}" data-label=""></span>))
        end
      end

      context "when the user belongs to another organization" do
        let(:user_organization) { other_organization }

        it { is_expected.to eq("Hi ") }
      end
    end
  end

  describe "to an attachment" do
    let(:content) { "See #{blob.to_global_id}" }
    let(:blob) { Decidim::Attachment.create!(attached_to:, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob }
    let(:attached_to) { process }
    let(:component) { create(:proposal_component, participatory_space: process) }

    it { is_expected.to include("/rails/active_storage/") }

    context "when its space is not published" do
      let(:process) { create(:participatory_process, :unpublished, organization:) }

      it { is_expected.to eq(content) }

      context "when an administrator edits the content" do
        subject(:rendered) { Decidim::ContentRenderers::BlobRenderer.new(content).render(editor: true) }

        let(:viewer) { create(:user, :confirmed, :admin, organization:) }

        it { is_expected.to eq(content) }
      end
    end

    context "when it is attached to a draft" do
      let(:attached_to) { create(:proposal, :draft, component:) }

      it { is_expected.to eq(content) }
    end

    context "when it is attached to a hidden proposal" do
      let(:attached_to) { create(:proposal, :hidden, component:) }

      it { is_expected.to eq(content) }
    end

    context "when the component it is attached to is not published" do
      let(:component) { create(:proposal_component, :unpublished, participatory_space: process) }
      let(:attached_to) { create(:proposal, component:) }

      it { is_expected.to eq(content) }
    end

    context "when its space is restricted and not published" do
      let(:process) { create(:participatory_process, :restricted, :unpublished, organization:) }

      it { is_expected.to eq(content) }
    end
  end
end
