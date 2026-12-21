# frozen_string_literal: true

require "crass"

module Decidim
  # 管理者が書く HTML ブロック用。AdminInputScrubber に加えて <style> と図形の <svg> を残す。
  # <style> は外部の読み込みや古いブラウザで処理を動かす書き方だけを取り除く。
  class HtmlContentBlockScrubber < AdminInputScrubber
    SVG_TAGS = %w(
      svg g defs symbol use path circle ellipse line polygon polyline rect
      text tspan textPath title desc linearGradient radialGradient stop
      clipPath mask pattern marker filter feGaussianBlur metadata switch
    ).flat_map { |tag| [tag, tag.downcase] }.uniq.freeze

    NESTED_AT_RULES = %w(media supports keyframes -webkit-keyframes).freeze
    DECLARATION_AT_RULES = %w(font-face).freeze
    BLOCKED_PROPERTIES = %w(behavior -moz-binding).freeze
    BLOCKED_FUNCTIONS = %w(expression src image-set -webkit-image-set cross-fade -webkit-cross-fade element).freeze

    # <style> の中の文字は、親の <style> で作り直すのでここでは触らない。
    def scrub(node)
      return CONTINUE if style_text?(node)
      return replace_style(node) if element_named?(node, "style")
      return scrub_use(node) { super } if element_named?(node, "use")

      super
    end

    private

    def style_text?(node)
      (node.text? || node.cdata?) && node.parent&.name == "style"
    end

    def element_named?(node, name)
      node.element? && node.name == name
    end

    # <use> は同じサイトのファイルしか読めないので、サイト内のパスの参照は残す（Decidim のアイコンを使う書き方）。
    def scrub_use(node)
      href = same_site_href(node)
      result = yield
      node["href"] = href if href && node.parent
      result
    end

    def custom_allowed_tags
      super + SVG_TAGS + %w(style)
    end

    def same_site_href(node)
      href = (node["href"] || node["xlink:href"]).to_s.strip
      href if same_site_path?(href)
    end

    def replace_style(node)
      css = clean_css(node.content)
      node.attribute_nodes.each(&:remove)
      node.children.each(&:remove)
      node.add_child(Nokogiri::XML::Text.new(css, node.document))
      STOP
    end

    # "<" は CSS の文字列の外では使えないので、エスケープしても意味は変わらない。</style> で抜け出させない。
    # 作り直した CSS は読み直すと別の形になりうる（コメントを外すと前後の字句がつながるなど）。
    # 読み直しても変わらないものだけを使い、変わるなら丸ごと捨てる。
    def clean_css(css)
      cleaned = clean_css_once(css)
      cleaned == clean_css_once(cleaned) ? cleaned : ""
    end

    def clean_css_once(css)
      tree = Crass.parse(css, preserve_comments: false)
      Crass::Parser.stringify(clean_rules(tree)).gsub("<") { "\\3c " }
    end

    def clean_rules(nodes)
      nodes.filter_map do |node|
        case node[:node]
        when :whitespace then node
        when :style_rule
          node[:children] = clean_declarations(node[:children])
          node
        when :at_rule then clean_at_rule(node)
        end
      end
    end

    def clean_at_rule(node)
      name = node[:name].to_s.downcase
      return if node[:block].nil?

      if NESTED_AT_RULES.include?(name)
        node[:block] = clean_rules(Crass::Parser.parse_rules(node[:block], preserve_comments: false))
      elsif DECLARATION_AT_RULES.include?(name)
        node[:block] = clean_declarations(Crass::Parser.parse_properties(node[:block], preserve_comments: false))
      else
        return
      end
      node
    end

    def clean_declarations(nodes)
      nodes.select do |node|
        case node[:node]
        when :whitespace, :semicolon then true
        when :property then allowed_property?(node)
        else false
        end
      end
    end

    def allowed_property?(node)
      return false if BLOCKED_PROPERTIES.include?(node[:name].to_s.downcase)

      allowed_tokens?(node[:children])
    end

    def allowed_tokens?(tokens)
      Array(tokens).all? do |token|
        case token[:node]
        when :url then allowed_url?(token[:value])
        when :function then allowed_function?(token)
        when :simple_block then allowed_tokens?(token[:value])
        when :bad_url then false
        else true
        end
      end
    end

    def allowed_function?(token)
      name = token[:name].to_s.downcase
      return false if BLOCKED_FUNCTIONS.include?(name)
      return allowed_tokens?(token[:value]) unless name == "url"

      strings = Array(token[:value]).select { |t| t[:node] == :string }
      strings.size == 1 && allowed_url?(strings.first[:value])
    end

    def allowed_url?(url)
      url = url.to_s.strip
      url.start_with?("https://", "#") || same_site_path?(url)
    end

    # ブラウザは "\" を "/" と読み、タブや改行を取り除くので、それを含むものは "//" と同じく外へ向きうる。
    def same_site_path?(url)
      url.start_with?("/") && !url.start_with?("//") && !url.match?(/[\s\\[:cntrl:]]/)
    end
  end
end
