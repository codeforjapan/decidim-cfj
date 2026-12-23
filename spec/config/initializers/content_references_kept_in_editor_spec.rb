# frozen_string_literal: true

require "rails_helper"

describe "References in content that are not rendered where content is edited" do
  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let(:record_organization) { organization }
  let(:process) { create(:participatory_process, organization: record_organization) }
  let(:component) { create(:proposal_component, participatory_space: process) }
  let(:proposal) { create(:proposal, :draft, component:, title: { en: "The title" }) }
  let(:content) { "See #{proposal.to_global_id}" }
  let(:kept) { %(See <span data-type="mentionResource" data-id="#{proposal.to_global_id}" data-label=""></span>) }

  before { DecidimCfjBlobRendererScope::Current.organization = organization }

  after { DecidimCfjBlobRendererScope::Current.reset }

  describe "in the editor" do
    subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(editor: true) }

    it { is_expected.to eq(kept) }

    context "when it is in an attribute" do
      let(:content) { %(<a href="#{proposal.to_global_id}">link</a>) }

      it { is_expected.to eq(content) }
    end

    context "when the component of the proposal is in the trash" do
      let(:proposal) { create(:proposal, component:, title: { en: "The title" }) }

      before do
        proposal
        component.destroy!
      end

      it { is_expected.to eq(kept) }

      context "when the proposal belongs to another organization" do
        let(:record_organization) { other_organization }

        it { is_expected.to eq("See ") }
      end
    end

    context "when the space of the proposal is in the trash" do
      let(:proposal) { create(:proposal, component:, title: { en: "The title" }) }

      before do
        proposal
        process.destroy!
      end

      it { is_expected.to eq(kept) }
    end

    context "when the proposal belongs to another organization" do
      let(:record_organization) { other_organization }

      it { is_expected.to eq("See ") }
    end

    context "when the organization is not known" do
      before { DecidimCfjBlobRendererScope::Current.reset }

      it { is_expected.to eq("See ") }
    end

    context "with a user who is blocked" do
      subject(:rendered) { Decidim::ContentRenderers::UserRenderer.new(content).render(editor: true) }

      let(:user) { create(:user, :confirmed, :blocked, organization:) }
      let(:content) { %(<a href="#{user.to_global_id}">link</a>) }

      it "keeps the reference in an attribute" do
        expect(rendered).to eq(content)
      end
    end
  end

  describe "in a plain text area" do
    subject(:rendered) { Decidim::ResourcePresenter.new(proposal).plain_locales({ "en" => content }, false) }

    it "keeps the reference, which is saved as it is" do
      expect(rendered).to eq(content)
      expect(Decidim::ContentProcessor.parse(rendered, current_organization: organization).rewrite).to eq(content)
    end

    context "when the proposal belongs to another organization" do
      let(:record_organization) { other_organization }

      it { is_expected.to eq("See ") }
    end

    context "with a user who is blocked" do
      subject(:rendered) { Decidim::ResourcePresenter.new(user).plain_locales({ "en" => content }, false) }

      let(:user) { create(:user, :confirmed, :blocked, organization:) }
      let(:content) { "Hi #{user.to_global_id}" }

      it "keeps the reference, which is saved as it is" do
        expect(rendered).to eq(content)
        expect(Decidim::ContentProcessor.parse(rendered, current_organization: organization).rewrite).to eq(content)
      end
    end
  end

  describe "where content is only shown" do
    subject(:rendered) { Decidim::ContentRenderers::MentionResourceRenderer.new(content).render(plain: true) }

    it { is_expected.to eq("See ") }
  end
end
