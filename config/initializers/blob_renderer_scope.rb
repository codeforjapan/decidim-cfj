# frozen_string_literal: true

# 本文中の blob の Global ID を URL に置き換えるのは、エディターで貼った画像と添付ファイルだけにする。
# リクエスト中は、その組織のものに限る。それ以外は存在しない blob と同じく空文字にする。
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

  def self.allowed?(blob, organization)
    return false unless blob.is_a?(ActiveStorage::Blob)

    blob.attachments.where(record_type: ALLOWED_RECORD_TYPES).any? do |attachment|
      organization.nil? || attachment.record.try(:organization) == organization
    end
  end

  protected

  def blob_url(blob, variation = nil)
    raise ActiveRecord::RecordNotFound unless DecidimCfjBlobRendererScope.allowed?(blob, Current.organization)

    super
  end
end

Rails.application.config.middleware.use DecidimCfjBlobRendererScope::Middleware

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::BlobRenderer.prepend(DecidimCfjBlobRendererScope) unless Decidim::ContentRenderers::BlobRenderer.include?(DecidimCfjBlobRendererScope)
end
