# frozen_string_literal: true

# Backport of decidim/decidim#18349 (0.32-stable #18350).
# Remove this file when upgrading to a Decidim version that includes it.
#
# The tooltip controller assigns the data attribute value to `innerHTML`.
# The browser decodes the entities of the attribute before that, so the markup
# has to be escaped as plain text or the tooltip content is decoded twice and
# interpreted as HTML (stored XSS).
module DecidimCfjTooltipEscape
  def with_tooltip(title, opts = {}, &)
    tooltip = content_tag(:p, title, id: opts[:id], class: opts[:class] || "bottom", role: "tooltip", "aria-hidden": "true")

    content_tag(:span,
                class: "inline-block",
                data: { controller: :tooltip,
                        "tooltip-tooltip-value": String.new(tooltip) }) do
      capture(&).html_safe
    end
  end
end

Decidim::TooltipHelper.prepend(DecidimCfjTooltipEscape)
