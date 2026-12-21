# frozen_string_literal: true

# HTML ブロックでは <style> と <svg> を残す。0.29 まではそのまま出していた。
module HtmlContentBlockScrubberOverride
  def html_content
    decidim_sanitize_editor_admin(
      translated_attribute(model.settings.html_content),
      scrubber: Decidim::HtmlContentBlockScrubber.new
    )
  end
end

Rails.application.config.to_prepare do
  Decidim::ContentBlocks::HtmlCell.prepend(HtmlContentBlockScrubberOverride)
end
