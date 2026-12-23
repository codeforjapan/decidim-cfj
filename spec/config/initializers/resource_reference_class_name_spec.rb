# frozen_string_literal: true

require "rails_helper"

describe "References to resources in content" do
  subject(:rendered) { Decidim::ContentProcessor.render_without_format(content, links: false) }

  let(:meeting) { create(:meeting, :published, title: { en: "The title" }) }
  let(:gid) { meeting.to_global_id.to_s }
  let(:content) { "See #{gid}" }

  before { DecidimCfjBlobRendererScope::Current.organization = meeting.organization }
  after { DecidimCfjBlobRendererScope::Current.reset }

  it { is_expected.to include("The title") }

  context "when the name of the class is written in another case" do
    let(:gid) { meeting.to_global_id.to_s.sub("Decidim::Meetings::Meeting", "decidim::meetings::meeting") }

    it { is_expected.to eq(content) }

    context "when it is in an attribute" do
      let(:content) { %(<a href="#{gid}">link</a>) }

      it { is_expected.to include(%(href="#{gid}")) }
    end
  end
end
