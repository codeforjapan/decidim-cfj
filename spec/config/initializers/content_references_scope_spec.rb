# frozen_string_literal: true

require "rails_helper"

describe "References in content" do
  subject(:rendered) { Decidim::ContentProcessor.render_without_format(content, links: false) }

  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let(:record_organization) { organization }
  let(:process) { create(:participatory_process, organization: record_organization) }
  let(:viewer) { nil }
  let(:member) { create(:user, :confirmed, organization:) }

  before do
    DecidimCfjBlobRendererScope::Current.organization = organization
    RequestStore.store[:current_user] = viewer
  end

  after do
    DecidimCfjBlobRendererScope::Current.reset
    RequestStore.store[:current_user] = nil
  end

  describe "to a proposal" do
    let(:content) { "See #{proposal.to_global_id}" }
    let(:component) { create(:proposal_component, participatory_space: process) }
    let(:proposal) { create(:proposal, component:, title: { en: "The title" }) }

    it { is_expected.to include("The title") }

    context "when it is a draft" do
      let(:proposal) { create(:proposal, :draft, component:, title: { en: "The title" }) }

      it { is_expected.to eq("See ") }

      context "when it is in an attribute" do
        let(:content) { %(<a href="#{proposal.to_global_id}">link</a>) }

        it { is_expected.to match(%r{\A<a href=""[^>]*>link</a>\z}) }
      end

      context "when it is rendered as plain text" do
        subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(plain: true) }

        it { is_expected.to eq("See ") }
      end

      context "when it is rendered for the editor" do
        subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(editor: true) }

        it "keeps the reference without the title" do
          expect(rendered).to eq(%(See <span data-type="mentionResource" data-id="#{proposal.to_global_id}" data-label=""></span>))
        end
      end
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
      let(:process) { create(:participatory_process, :unpublished, organization: record_organization) }

      it { is_expected.to eq("See ") }
    end

    context "when its space is restricted" do
      let(:process) { create(:participatory_process, :restricted, organization: record_organization) }

      it { is_expected.to eq("See ") }

      context "with a member of the space" do
        let(:viewer) { member }

        before { create(:member, user: member, participatory_space: process) }

        it { is_expected.to include("The title") }
      end

      context "when it is rendered for the editor" do
        subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(editor: true) }

        it "keeps the reference without the title" do
          expect(rendered).to eq(%(See <span data-type="mentionResource" data-id="#{proposal.to_global_id}" data-label=""></span>))
        end
      end
    end

    context "when its space is transparent" do
      let(:process) { create(:participatory_process, :transparent, organization: record_organization) }

      it { is_expected.to include("The title") }
    end

    context "when its component is in the trash" do
      before do
        proposal
        component.destroy!
      end

      it { is_expected.to eq("See ") }
    end

    context "when it belongs to another organization" do
      let(:record_organization) { other_organization }

      it { is_expected.to eq("See ") }

      context "when it is in an attribute" do
        let(:content) { %(<a href="#{proposal.to_global_id}">link</a>) }

        it { is_expected.to match(%r{\A<a href=""[^>]*>link</a>\z}) }
      end

      context "when it is rendered as plain text" do
        subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(plain: true) }

        it { is_expected.to eq("See ") }
      end

      context "when it is rendered for a plain text area" do
        subject(:rendered) { Decidim::ResourcePresenter.new(proposal).plain_locales({ "en" => content }, false) }

        it { is_expected.to eq("See ") }
      end

      context "when it is rendered for the editor" do
        subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(editor: true) }

        it { is_expected.to eq("See ") }
      end
    end
  end

  describe "to a proposal that does not exist" do
    subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(plain: true) }

    let(:content) { "See gid://decidim-app/Decidim::Proposals::Proposal/999999" }

    it { is_expected.to eq("See ") }
  end

  describe "to a meeting" do
    let(:content) { "See #{meeting.to_global_id}" }
    let(:meeting) { create(:meeting, :published, component: create(:meeting_component, participatory_space: process), title: { en: "The title" }) }

    it { is_expected.to include("The title") }

    context "when it belongs to another organization" do
      let(:record_organization) { other_organization }

      it { is_expected.to eq("See ") }
    end

    context "when it is not published" do
      let(:meeting) { create(:meeting, component: create(:meeting_component, participatory_space: process), title: { en: "The title" }) }

      it { is_expected.to eq("See ") }
    end

    context "when it is private" do
      let(:meeting) do
        create(:meeting, :published, private_meeting: true, transparent: false,
                                     component: create(:meeting_component, participatory_space: process), title: { en: "The title" })
      end

      it { is_expected.to eq("See ") }

      context "with a user registered in the meeting" do
        let(:viewer) { member }

        before { create(:registration, meeting:, user: member) }

        it { is_expected.to include("The title") }
      end

      context "with another user" do
        let(:viewer) { member }

        it { is_expected.to eq("See ") }
      end

      context "when it is transparent" do
        before { meeting.update!(transparent: true) }

        it { is_expected.to include("The title") }
      end
    end
  end

  describe "to a user" do
    let(:content) { "Hi #{user.to_global_id}" }
    let(:user) { create(:user, :confirmed, organization: record_organization, nickname: "the_nickname") }

    it { is_expected.to include("@the_nickname") }

    context "when the user is deleted" do
      let(:user) { create(:user, :confirmed, :deleted, organization: record_organization) }

      it { is_expected.to eq("Hi ") }
    end

    context "when the user is blocked" do
      let(:user) { create(:user, :confirmed, :blocked, organization: record_organization, nickname: "the_nickname") }

      it { is_expected.to eq("Hi ") }

      context "when it is rendered for the editor" do
        subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(editor: true) }

        it "keeps the reference without the nickname" do
          expect(rendered).to eq(%(Hi <span data-type="mention" data-id="#{user.to_global_id}" data-label=""></span>))
        end
      end
    end

    context "when the user belongs to another organization" do
      let(:record_organization) { other_organization }

      it { is_expected.to eq("Hi ") }

      context "when it is in an attribute" do
        let(:content) { %(<a href="#{user.to_global_id}">link</a>) }

        it { is_expected.to match(%r{\A<a href=""[^>]*>link</a>\z}) }
      end

      context "when it is rendered as plain text" do
        subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(plain: true) }

        it { is_expected.to eq("Hi ") }
      end

      context "when it is rendered for the editor" do
        subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(editor: true) }

        it { is_expected.to eq("Hi ") }
      end
    end
  end

  describe "to a user that does not exist" do
    subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(plain: true) }

    let(:content) { "Hi gid://decidim-app/Decidim::User/999999" }

    it { is_expected.to eq("Hi ") }
  end

  describe "when the organization is not known" do
    let(:proposal) { create(:proposal, component: create(:proposal_component, participatory_space: process), title: { en: "The title" }) }
    let(:user) { create(:user, :confirmed, organization:, nickname: "the_nickname") }

    before { DecidimCfjBlobRendererScope::Current.reset }

    context "with a reference to a proposal" do
      let(:content) { "See #{proposal.to_global_id}" }

      it { is_expected.to eq("See ") }

      context "when it is rendered for the editor" do
        subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(editor: true) }

        it { is_expected.to eq("See ") }
      end
    end

    context "with a reference to a user" do
      let(:content) { "Hi #{user.to_global_id}" }

      it { is_expected.to eq("Hi ") }
    end
  end
end
