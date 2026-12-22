# frozen_string_literal: true

require "rails_helper"

describe "References in content" do
  subject(:rendered) { Decidim::ContentProcessor.render_without_format(content, links: false) }

  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let(:record_organization) { organization }
  let(:process) { create(:participatory_process, organization: record_organization) }

  before { DecidimCfjBlobRendererScope::Current.organization = organization }

  after { DecidimCfjBlobRendererScope::Current.reset }

  describe "to a proposal" do
    let(:content) { "See #{proposal.to_global_id}" }
    let(:proposal) { create(:proposal, component: create(:proposal_component, participatory_space: process), title: { en: "The title" }) }

    it { is_expected.to include("The title") }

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
  end

  describe "to a user" do
    let(:content) { "Hi #{user.to_global_id}" }
    let(:user) { create(:user, :confirmed, organization: record_organization, nickname: "the_nickname") }

    it { is_expected.to include("@the_nickname") }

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
    end

    context "with a reference to a user" do
      let(:content) { "Hi #{user.to_global_id}" }

      it { is_expected.to eq("Hi ") }
    end
  end
end
