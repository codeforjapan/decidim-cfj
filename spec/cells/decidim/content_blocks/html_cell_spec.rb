# frozen_string_literal: true

require "rails_helper"

module Decidim
  module ContentBlocks
    describe HtmlCell, type: :cell do
      subject(:output) { Nokogiri::HTML5.fragment(cell("decidim/content_blocks/html", content_block).html_content) }

      let(:organization) { create(:organization) }
      let(:content_block) do
        create(:content_block, organization:, manifest_name: :html, scope_name: :homepage, settings: { html_content: { en: html } })
      end
      let(:style) { output.at_css("style")&.content.to_s }

      controller Decidim::PagesController

      before { allow(controller).to receive(:current_organization).and_return(organization) }

      context "with a style element" do
        let(:html) do
          <<~HTML
            <style media="screen">
              @import url(https://example.org/x.css);
              .a > b { color: red; background: url(https://example.org/a.png) no-repeat; }
              .c { background: url("/rails/active_storage/a.png"); fill: url(#grad); }
              .d { background: url(javascript:alert(1)); color: blue; }
              .e { width: expression(alert(1)); behavior: url(/x.htc); -moz-binding: url(/x.xml); height: 1px; }
              .f { background: url(http://example.org/a.png); background-image: image-set("https://example.org/a.png" 1x); }
              @media (max-width: 600px) { .g { display: none !important; background: url(data:image/png;base64,AAAA); } }
              @keyframes k { 0% { opacity: 0 } 100% { opacity: 1 } }
              @font-face { font-family: x; src: url("https://example.org/a.woff"); }
              @namespace svg url(http://www.w3.org/2000/svg);
            </style>
            <p>text</p>
          HTML
        end

        it "keeps the style element without its attributes and shows no CSS as text" do
          expect(output.at_css("style").attributes).to be_empty
          expect(output.css(".rich-text-display > *:not(style)").text).not_to include("color")
        end

        it "keeps safe rules" do
          expect(style).to include(".a > b")
          expect(style).to include("url(https://example.org/a.png) no-repeat")
          expect(style).to include('url("/rails/active_storage/a.png")')
          expect(style).to include("url(#grad)")
          expect(style).to include("color: blue")
          expect(style).to include("height: 1px")
          expect(style).to include("@media (max-width: 600px)")
          expect(style).to include("display: none !important")
          expect(style).to include("@keyframes k")
          expect(style).to include("@font-face")
          expect(style).to include("https://example.org/a.woff")
        end

        it "removes rules that load from elsewhere or run code" do
          expect(style).not_to include("@import")
          expect(style).not_to include("@namespace")
          expect(style).not_to include("javascript")
          expect(style).not_to include("expression")
          expect(style).not_to include("behavior")
          expect(style).not_to include("binding")
          expect(style).not_to include("http://example.org")
          expect(style).not_to include("image-set")
          expect(style).not_to include("data:")
        end
      end

      context "when comments split a function name" do
        let(:html) { %(<style>.a{background:u/**/rl(http://example.org/a.png)} .b{background:ima/**/ge-set("http://example.org/b.png" 1x)} .c{color:red}</style>) }

        it "does not join them into a URL" do
          expect(style).not_to match(/url\(\s*["']?http:/i)
          expect(style).not_to match(/image-set\(/i)
        end
      end

      context "when the cleaned CSS would change when read again" do
        let(:html) { %(<style>.a{color:red}</style>) }

        before do
          allow_any_instance_of(Decidim::HtmlContentBlockScrubber).to receive(:clean_css_once).and_return(".a{color:red}", ".a{color:blue}") # rubocop:disable RSpec/AnyInstance
        end

        it "drops the whole stylesheet" do
          expect(style).to eq("")
        end
      end

      context "when the CSS tries to close the style element" do
        let(:html) { %(<style>.a { content: "\\3c/style><img src=x onerror=alert(1)>"; }</style><style>.b{}</style>) }

        it "does not let markup escape from the style element" do
          expect(output.css("img")).to be_empty
          expect(output.css("style").size).to eq(2)
        end
      end

      context "when the CSS contains a less-than sign" do
        let(:html) { %(<style>.a::before { content: "<"; } .b{color:red}</style>) }

        it "escapes it as a CSS character" do
          expect(style).to include('content: "\\3c "')
          expect(style).to include(".b{color:red}")
        end
      end

      context "with URLs written to slip past the check" do
        let(:html) do
          <<~'HTML'
            <style>
              .a { background: URL(http://example.org/a.png); }
              .b { background: u\72l(http://example.org/b.png); }
              .c { background: url("\68ttp://example.org/c.png"); }
              .d { background: url(/\example.org/d.png); }
              .e { background: url("/	/example.org/e.png"); }
              .f { color: red; @import url(https://example.org/x.css); }
              @media screen { @import url(https://example.org/y.css); .g { color: blue; } }
            </style>
          HTML
        end

        it "removes them" do
          expect(style).not_to include("example.org")
          expect(style).not_to include("@import")
          expect(style).to include("color: blue")
        end
      end

      context "when a style element is closed early" do
        let(:html) { %(<style>.a { content: "</style><script>alert(1)</script>"; }</style>) }

        it "still removes the script" do
          expect(output.css("script")).to be_empty
        end
      end

      context "with an svg element" do
        let(:html) do
          <<~HTML
            <svg viewBox="0 0 10 10" width="10" onload="alert(1)">
              <defs><linearGradient id="g"><stop offset="0" stop-color="red"/></linearGradient></defs>
              <path d="M0 0L10 10" fill="url(#g)"/>
              <use href="#g"/>
              <use href="https://example.org/a.svg#x"/>
              <use href="//example.org/b.svg#x"/>
              <use href="/decidim-packs/media/images/icons.svg#ri-arrow"/>
              <script>alert(1)</script>
              <foreignObject><p>x</p></foreignObject>
              <a href="javascript:alert(1)"><text>t</text></a>
              <animate attributeName="href" to="javascript:alert(1)"/>
              <set attributeName="onclick" to="alert(1)"/>
            </svg>
          HTML
        end

        it "keeps the drawing" do
          svg = output.at_css("svg")
          expect(svg).to be_present
          expect(svg["viewbox"] || svg["viewBox"]).to eq("0 0 10 10")
          expect(output.at_css("path")["d"]).to eq("M0 0L10 10")
          expect(output.css("stop").size).to eq(1)
          expect(output.css("use").map { |u| u["href"] }.compact).to contain_exactly("#g", "/decidim-packs/media/images/icons.svg#ri-arrow")
        end

        it "removes what can run code or load from elsewhere" do
          expect(output.at_css("svg")["onload"]).to be_nil
          expect(output.css("script, foreignObject, foreignobject, animate, set")).to be_empty
          expect(output.to_html).not_to include("javascript")
          expect(output.to_html).not_to include("example.org")
        end
      end

      context "with markup hidden where svg reads HTML" do
        let(:html) do
          %(<svg><style><img src=x onerror=alert(1)></style><title><img src=x onerror=alert(2)></title><desc>&lt;img src=x onerror=alert(3)&gt;</desc></svg>)
        end

        it "lets nothing run" do
          html5 = Nokogiri::HTML5.fragment(output.to_html)
          expect(html5.css("img[onerror], script")).to be_empty
          expect(html5.to_html).not_to match(/<img[^>]*onerror/)
        end
      end

      context "with a use element written with xlink:href" do
        let(:html) { %(<svg><use xlink:href="/decidim-packs/media/images/icons.svg#a"/><linearGradient id="g" href="https://example.org/g.svg#x"/></svg>) }

        it "keeps the site path as href and drops other references" do
          expect(output.at_css("use")["href"]).to eq("/decidim-packs/media/images/icons.svg#a")
          expect(output.to_html).not_to include("example.org")
        end
      end

      context "when the block is on a process landing page" do
        let(:content_block) do
          create(:content_block, organization:, manifest_name: :html, scope_name: :participatory_process_homepage, scoped_resource_id: 1,
                                 settings: { html_content: { en: "<style>.a{color:red}</style>" } })
        end

        it "keeps the style element" do
          expect(style).to include(".a{color:red}")
        end
      end

      context "with other tags" do
        let(:html) { %(<form><input></form><button>b</button><script>x</script><iframe src="https://www.youtube.com/embed/x"></iframe>) }

        it "keeps removing them and keeps iframes behind the consent" do
          expect(output.css("form, input, button, script")).to be_empty
          expect(output.at_css(".disabled-iframe")).to be_present
        end
      end
    end
  end

  describe "other rich text" do
    let(:helper) { Class.new { include Decidim::SanitizeHelper }.new }

    it "still removes style and svg" do
      html = helper.decidim_sanitize_editor_admin(%(<style>.a{color:red}</style><svg><path d="M0 0"/></svg>))
      expect(html).not_to include("<style")
      expect(html).not_to include("<svg")
    end
  end
end
