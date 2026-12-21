# frozen_string_literal: true

# The patterns of the renderers of proposals and meetings ignore case, so a
# match can name a class that does not exist. Such a match is not a
# reference and stays as it is.
module DecidimCfjResourceReferenceClassName
  private

  def replace_match(match, context, on_missing:)
    return match unless GlobalID.parse(match)&.model_name&.safe_constantize

    super
  end
end

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::ResourceRenderer.prepend(DecidimCfjResourceReferenceClassName)
end
