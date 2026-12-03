# frozen_string_literal: true

# Serves the most recent open data export when several attachments share the
# filename. Upstream takes the first one of an unordered collection, which is
# the oldest in practice.
module DecidimOpenDataLatestFilePatch
  private

  def open_data_file_for_resource(resource)
    current_organization.open_data_files_attachments
                        .joins(:blob)
                        .where(active_storage_blobs: { filename: current_organization.open_data_file_path(resource) })
                        .order(created_at: :desc, id: :desc)
                        .first
  end
end

Rails.application.config.to_prepare do
  Decidim::OpenDataController.prepend(DecidimOpenDataLatestFilePatch)
end
