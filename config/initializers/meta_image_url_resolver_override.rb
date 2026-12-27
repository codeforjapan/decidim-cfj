# frozen_string_literal: true

# Looks up a blob by ID only for the GlobalIDs that the editor stores. The last
# URL segment was looked up as an ID, so a file name such as "7ba662.jpg" was
# cast to ID 7 and picked an unrelated blob as the meta image.
#
# Also skips blobs that cannot be resized, such as a PDF, which raised while
# rendering the whole page.
#
# A GlobalID resolves only to the blobs that BlobRenderer would show publicly.
Rails.application.config.to_prepare do
  module DecidimMetaImageUrlResolverBlobIdPatch
    def resolve
      return unless blob&.variable?

      super
    end

    private

    def find_blob_by_id(_blob_id)
      nil
    end

    # The GlobalID may be followed by a variation key, which
    # GlobalID::Locator does not resolve.
    # Any other gid is not resolved, as GlobalID::Locator also accepts
    # suffixes such as "?a=1" or ".jpg" and percent-encoded IDs.
    def find_blob_from_url(url)
      return super unless url.start_with?("gid://")

      blob_id = url[%r{\Agid://[^/]+/ActiveStorage::Blob/(\d+)(?:/|\z)}, 1]
      return unless blob_id

      blob = ActiveStorage::Blob.find_by(id: blob_id)
      record = DecidimCfjBlobRendererScope.published_record_for(blob, organization)
      return if record.nil? || (record.is_a?(Decidim::Attachment) && record.private_download_required?)

      blob
    end
  end

  Decidim::MetaImageUrlResolver.prepend(DecidimMetaImageUrlResolverBlobIdPatch)
end
