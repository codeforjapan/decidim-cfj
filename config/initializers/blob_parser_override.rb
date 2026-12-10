# frozen_string_literal: true

# Override Decidim's BlobParser to also handle S3 URLs
# This ensures that S3 URLs are converted to Global IDs when content is saved

# Add S3 URL pattern to match S3 URLs
S3_URL_REGEX = %r{
  https://
  [^/]+\.s3[^/]*\.amazonaws\.com/
  [^"'\s]+
}x

# An attachment of a private space is rendered as its private download, which
# BlobParser does not recognize. Turn it back into the GlobalID of the blob, only
# for an attachment of the current organization and only when the URL starts there.
PRIVATE_DOWNLOAD_URL_REGEX = %r{(?<![^"'\s=(>])(?:https?://[^/"'\s<>]+)?(?:/[a-z]{2}(?:-[A-Za-z]{2})?)?/private_downloads/([^/?#"'\s<>]+)(?:[?#][^"'\s<>]*)?}

Rails.application.config.to_prepare do
  # Extend the existing BlobParser with S3 URL handling
  Decidim::ContentParsers::BlobParser.class_eval do
    # Store original rewrite method
    alias_method :original_rewrite, :rewrite unless method_defined?(:original_rewrite)

    def rewrite
      # First, run the original blob replacement
      content_after_blobs = original_rewrite

      # Then, replace S3 URLs
      replace_private_downloads(replace_s3_urls(content_after_blobs))
    end

    private

    # Only attachments: a private export or an ID document keeps its URL.
    def replace_private_downloads(text)
      organization = DecidimCfjBlobRendererScope::Current.organization || context.try(:[], :current_organization)
      return text if organization.nil?

      text.gsub(PRIVATE_DOWNLOAD_URL_REGEX) do |match|
        payload = Decidim::PrivateDownload.verifier.verify(Regexp.last_match(1), purpose: Decidim::PrivateDownload::VERIFIER_PURPOSE)
        attachment = GlobalID::Locator.locate(payload["gid"], only: Decidim::Attachment) if payload["attachment_name"] == "file"
        next match unless attachment&.file&.attached? && attachment.organization == organization

        attachment.file.blob.to_global_id.to_s
      rescue ActiveSupport::MessageVerifier::InvalidSignature, ActiveRecord::RecordNotFound, TypeError
        match
      end
    end

    def replace_s3_urls(text)
      text.gsub(S3_URL_REGEX) do |match|
        # Try to convert S3 URL to Global ID
        global_id = Decidim::Cfj::UrlConverter.s3_url_to_global_id(match)

        # If conversion successful, use Global ID; otherwise keep original URL
        global_id || match
      end
    end
  end
end
