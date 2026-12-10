# frozen_string_literal: true

# Decidim::IframeDisabler wraps each iframe in an HTML comment before the
# scrubber runs, and the data consent script puts the comment back as markup.
# Keep only the attributes an embed needs before the iframe is wrapped.
module IframeDisablerAttributesOverride
  ALLOWED_ATTRIBUTES = %w(
    src title width height allowfullscreen frameborder style scrolling
    allow loading referrerpolicy sandbox
  ).freeze

  private

  def disable_iframes(node)
    # Only the comments added by IframeDisabler itself should reach the page.
    return node.remove if node.comment?

    node.remove_class("disabled-iframe") if node.element?
    restrict_iframe_attributes(node) if node.name == "iframe"
    super
  end

  def restrict_iframe_attributes(node)
    node.children.each(&:remove)
    node.attribute_nodes.each do |attribute|
      attribute.remove unless ALLOWED_ATTRIBUTES.include?(attribute.name)
    end

    node.remove_attribute("src") unless https_url?(node["src"])
    node["style"] = Loofah::HTML5::Scrub.scrub_css(node["style"]) if node["style"]
  end

  # "<" and ">" never appear in a usable URL and could end the comment.
  def https_url?(value)
    url = value.to_s.strip
    !url.match?(/[<>]/) && URI.parse(url).is_a?(URI::HTTPS)
  rescue URI::InvalidURIError
    false
  end
end

Rails.application.config.to_prepare do
  Decidim::IframeDisabler.prepend(IframeDisablerAttributesOverride)
end
