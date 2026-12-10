# frozen_string_literal: true

require "rails_helper"

RSpec.describe IframeDisablerAttributesOverride do
  subject(:html) { Decidim::IframeDisabler.new(input).perform }

  let(:restored) do
    comment = Nokogiri::HTML::DocumentFragment.parse(html).at_css(".disabled-iframe").children.find(&:comment?)
    Nokogiri::HTML::DocumentFragment.parse(comment.content)
  end
  let(:iframe) { restored.at_css("iframe") }

  context "with an embed produced by the editor" do
    let(:input) do
      %(<iframe src="https://www.youtube.com/embed/abc" title="Video" width="560" height="315" frameborder="0" allowfullscreen="true" style="width: 100%;"></iframe>)
    end

    it "keeps the embed attributes" do
      expect(iframe.to_h).to eq(
        "src" => "https://www.youtube.com/embed/abc",
        "title" => "Video",
        "width" => "560",
        "height" => "315",
        "frameborder" => "0",
        "allowfullscreen" => "true",
        "style" => "width:100%;",
        "scrolling" => "no"
      )
    end
  end

  context "with attributes outside the allowlist" do
    let(:input) { %(<iframe src="https://example.org/" srcdoc="<script>alert(1)</script>" onload="alert(1)"></iframe>) }

    it "removes them" do
      expect(iframe.to_h.keys).to contain_exactly("src", "title", "scrolling")
    end
  end

  context "with a non-https src" do
    let(:input) { %(<iframe src="javascript:alert(1)"></iframe>) }

    it "removes the src" do
      expect(iframe["src"]).to be_nil
    end
  end

  context "with an https src that is not a valid URI" do
    let(:input) { %(<iframe src="https://example.jp/動画 1"></iframe>) }

    it "removes the src" do
      expect(iframe["src"]).to be_nil
    end
  end

  context "with a protocol-relative src" do
    let(:input) { %(<iframe src="//www.youtube.com/embed/abc"></iframe>) }

    it "removes the src" do
      expect(iframe["src"]).to be_nil
    end
  end

  context "with an https src containing angle brackets" do
    let(:input) { %(<iframe src="https://example.org/?q=<x>"></iframe>) }

    it "removes the src" do
      expect(iframe["src"]).to be_nil
    end
  end

  context "with a value that would close the comment" do
    let(:input) { %(<iframe src="https://example.org/a--b" title="--><img src=x onerror=alert(1)>--!>"></iframe>) }

    it "keeps the whole iframe inside the comment" do
      expect(restored.element_children.map(&:name)).to eq(%w(iframe))
    end

    it "keeps the values as written" do
      expect(iframe.to_h.slice("src", "title")).to eq(
        "src" => "https://example.org/a--b",
        "title" => "--><img src=x onerror=alert(1)>--!>"
      )
    end
  end

  context "with content inside the iframe" do
    let(:input) { %(<iframe src="https://example.org/"><!-- a --><img src=x onerror=alert(1)></iframe>) }

    it "keeps the whole iframe inside the comment" do
      expect(Nokogiri::HTML::DocumentFragment.parse(html).at_css(".disabled-iframe").element_children).to be_empty
    end
  end

  context "with comments in the input" do
    let(:input) { %(<p>a<!-- b --></p><div class="disabled-iframe"><!-- <p>c</p> --></div><iframe src="https://example.org/"></iframe>) }
    let(:comments) { Nokogiri::HTML::DocumentFragment.parse(html).xpath(".//comment()") }

    it "keeps only the comment of the wrapped iframe" do
      expect(comments.map { |comment| Nokogiri::HTML::DocumentFragment.parse(comment.content).element_children.map(&:name) }).to eq([%w(iframe)])
    end

    it "keeps only the wrapper of the iframe" do
      expect(Nokogiri::HTML::DocumentFragment.parse(html).css(".disabled-iframe").size).to eq(1)
    end
  end

  context "with a style that is not safe" do
    let(:input) { %(<iframe src="https://example.org/" style="background: url(javascript:alert(1))"></iframe>) }

    it "scrubs the style" do
      expect(iframe["style"]).not_to include("javascript")
    end
  end
end
