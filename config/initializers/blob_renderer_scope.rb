# frozen_string_literal: true

# Renders a blob GlobalID in content only for editor images and attachments,
# of the current organization during a request. Other blobs keep the GlobalID
# as it is, so that saving the form does not drop the reference.
# An attachment of a private space links to its private download.
module DecidimCfjBlobRendererScope
  ALLOWED_RECORD_TYPES = %w(Decidim::EditorImage Decidim::DecidimAwesome::EditorImage Decidim::Attachment).freeze

  class Hidden < StandardError; end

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

    source_of(blob).attachments.where(record_type: ALLOWED_RECORD_TYPES).includes(:record).filter_map(&:record).find do |record|
      shown_in?(record, organization)
    end
  end

  # The image of a variant is shown as the blob it was made from. Saving
  # content rendered with a processed variant stores the image of the variant.
  def self.source_of(blob)
    blob.attachments.find_by(record_type: "ActiveStorage::VariantRecord")&.record&.blob || blob
  end

  # A record whose owner cannot be resolved is not shown.
  def self.shown_in?(record, organization)
    return false if record.is_a?(Decidim::Attachment) && space_of(record.attached_to).nil?

    owner = record.organization
    owner.present? && (organization.nil? || owner == organization)
  rescue NameError, ActiveRecord::RecordNotFound => e
    Rails.logger.warn("[blob_renderer_scope] #{record.class.name}##{record.id} is not shown (#{e.class})")
    false
  end

  # The participatory space an attachment belongs to, directly or through a
  # component. An attachment without one, such as a file of a response to a
  # questionnaire, is not shown.
  def self.space_of(resource)
    return resource if resource.is_a?(Decidim::Participable)

    resource.try(:component)&.participatory_space
  end

  protected

  def blob_url(blob, variation = nil)
    @cfj_blob_records ||= {}
    key = blob.try(:id)
    @cfj_blob_records[key] = DecidimCfjBlobRendererScope.record_for(blob, Current.organization) unless @cfj_blob_records.has_key?(key)
    record = @cfj_blob_records[key]
    raise Hidden unless record
    return record.url if record.is_a?(Decidim::Attachment) && record.private_download_required?

    # The variation comes from the content, so apply only the transformations
    # that DecidimCfjBlobVariation allows, or show the blob as it is.
    variation = DecidimCfjBlobVariation.normalize_hash(variation) if variation
    variation = nil unless blob.try(:variable?)
    super
  end

  private

  # A broken variation key failed the whole page: decoding raises ArgumentError
  # or JSON::ParserError, whose rescue upstream names JSON::ParseError (NameError).
  def replace_match(match, context, on_missing:)
    super
  rescue Hidden, ArgumentError, NameError
    match
  end
end

Rails.application.config.middleware.use DecidimCfjBlobRendererScope::Middleware

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::BlobRenderer.prepend(DecidimCfjBlobRendererScope)
end
