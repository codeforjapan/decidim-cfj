# frozen_string_literal: true

require "rails_helper"

# 本家 decidim/decidim#18349（0.32-stable #18350）の写し。
RSpec.describe Decidim::TooltipHelper do
  describe "#with_tooltip" do
    subject(:tooltip) do
      html = helper.with_tooltip(title) { "Trigger" }
      attribute = Nokogiri::HTML.fragment(html).at_css("[data-tooltip-tooltip-value]")

      # ブラウザが属性の値をデコードし、tooltip の JS がそれを HTML として読む動きを再現する
      Nokogiri::HTML.fragment(attribute["data-tooltip-tooltip-value"])
    end

    context "when the title contains an HTML injection" do
      let(:title) { "<img src=x onerror=alert(1)>" }

      it "renders the content as text" do
        expect(tooltip.css("img")).to be_empty
        expect(tooltip.text).to eq("<img src=x onerror=alert(1)>")
      end
    end

    context "when the title contains an entity-encoded HTML injection" do
      let(:title) { helper.strip_tags("&lt;img src=x onerror=alert(1)&gt;") }

      it "renders the content as text" do
        expect(tooltip.css("img")).to be_empty
        expect(tooltip.text).to eq("<img src=x onerror=alert(1)>")
      end
    end

    context "when the title contains HTML entities" do
      let(:title) { "Tom & Jerry" }

      it "renders the content as text" do
        expect(tooltip.text).to eq("Tom & Jerry")
      end
    end

    context "when the title contains safe HTML" do
      let(:title) { "<strong>Bold</strong>".html_safe }

      it "renders the HTML markup" do
        expect(tooltip.at_css("p strong")).to be_present
      end
    end
  end
end
