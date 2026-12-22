# frozen_string_literal: true

module Decidim
  # 管理者が書く HTML ブロック用。AdminInputScrubber に加えて <style> と図形の <svg> を残す。
  class HtmlContentBlockScrubber < AdminInputScrubber
    SVG_TAGS = %w(
      svg g defs symbol use path circle ellipse line polygon polyline rect
      text tspan textPath title desc linearGradient radialGradient stop
      clipPath mask pattern marker metadata switch
      filter feGaussianBlur feOffset feFlood feComposite feMerge feMergeNode
      feBlend feColorMatrix feDropShadow
    ).flat_map { |tag| [tag, tag.downcase] }.uniq.freeze

    # Loofah の許可リストに無い、グラデーションとフィルタの属性。HTML4 の解析で小文字になるので両方入れる。
    SVG_ATTRIBUTES = %w(
      gradientTransform clipPathUnits in in2 result operator mode values
      k1 k2 k3 k4 flood-color flood-opacity
    ).flat_map { |attr| [attr, attr.downcase] }.uniq.freeze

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

    def custom_allowed_attributes
      super + SVG_ATTRIBUTES
    end

    def same_site_href(node)
      href = (node["href"] || node["xlink:href"]).to_s.strip
      href if same_site_path?(href)
    end

    def replace_style(node)
      css = escape_markup(node.content)
      node.attribute_nodes.each { |attr| attr.remove unless attr.name == "media" }
      node.children.each(&:remove)
      node.add_child(Nokogiri::XML::Text.new(css, node.document))
      STOP
    end

    # CSS の中身は検査しない（外部の読み込みをどこまで許すかは CSP で決める）。
    # <svg> の中の <style> はブラウザが中身をタグとして読むので、タグの始まりになる "<" だけを CSS のエスケープにする。
    # これで </style> で抜け出すこともできない。"(width < 600px)" のような "<" はそのまま残る。
    def escape_markup(css)
      css.gsub(%r{<(?=[A-Za-z/!?])}) { "\\3c " }
    end

    # style 属性も CSS なので中身は検査しない。属性の値なのでタグは作れない。
    def scrub_css_attribute(_node); end

    # ブラウザは "\" を "/" と読み、タブや改行を取り除くので、それを含むものは "//" と同じく外へ向きうる。
    def same_site_path?(url)
      url.start_with?("/") && !url.start_with?("//") && !url.match?(/[\s\\[:cntrl:]]/)
    end
  end
end
