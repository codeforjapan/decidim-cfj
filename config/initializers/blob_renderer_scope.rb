# frozen_string_literal: true

# 本文中の blob の Global ID を URL に置き換えるのは、エディターで貼った画像と添付ファイルだけにする。
# リクエスト中は、その組織のものに限る。それ以外は存在しない blob と同じく空文字にする。
# 非公開のスペースの添付ファイルは、権限を確かめる非公開ダウンロードの URL にする。
module DecidimCfjBlobRendererScope
  ALLOWED_RECORD_TYPES = %w(Decidim::EditorImage Decidim::DecidimAwesome::EditorImage Decidim::Attachment).freeze

  class Current < ActiveSupport::CurrentAttributes
    attribute :organization
  end

  class Middleware
    def initialize(app)
      @app = app
    end

    def call(env)
      Current.organization = env["decidim.current_organization"]
      @app.call(env)
    end
  end

  def self.record_for(blob, organization)
    return unless blob.is_a?(ActiveStorage::Blob)

    blob.attachments.where(record_type: ALLOWED_RECORD_TYPES).map(&:record).find do |record|
      record && (organization.nil? || record.try(:organization) == organization)
    end
  end

  protected

  def blob_url(blob, variation = nil)
    @cfj_blob_records ||= {}
    key = blob.try(:id)
    @cfj_blob_records[key] = DecidimCfjBlobRendererScope.record_for(blob, Current.organization) unless @cfj_blob_records.has_key?(key)
    record = @cfj_blob_records[key]
    raise ActiveRecord::RecordNotFound unless record
    return record.url if record.is_a?(Decidim::Attachment) && record.private_download_required?

    super
  end
end

Rails.application.config.middleware.use DecidimCfjBlobRendererScope::Middleware

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::BlobRenderer.prepend(DecidimCfjBlobRendererScope) unless Decidim::ContentRenderers::BlobRenderer.include?(DecidimCfjBlobRendererScope)
end
