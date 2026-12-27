# frozen_string_literal: true

# Renders a blob GlobalID in content only for editor images and attachments,
# of the current organization during a request. Other blobs keep the GlobalID
# as it is, so that saving the form does not drop the reference.
# An attachment of a private space links to its private download.
module DecidimCfjBlobRendererScope
  ALLOWED_RECORD_TYPES = %w(Decidim::EditorImage Decidim::DecidimAwesome::EditorImage Decidim::Attachment).freeze

  class Hidden < StandardError; end

  class Current < ActiveSupport::CurrentAttributes
    attribute :organization, :editor, :viewer_dependent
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

  # Renders for the editor where the caller does not pass the option.
  def self.for_editor
    previous = Current.editor
    Current.editor = true
    yield
  ensure
    Current.editor = previous
  end

  # The first record of the blob in the organization, whether it is published
  # or not.
  def self.record_for(blob, organization)
    records_for(blob, organization).first
  end

  # The first record of the blob that is published and not hidden.
  def self.published_record_for(blob, organization)
    records_for(blob, organization).find { |record| published?(record) }
  end

  def self.records_for(blob, organization)
    return [] unless blob.is_a?(ActiveStorage::Blob)

    source_of(blob).attachments.where(record_type: ALLOWED_RECORD_TYPES).includes(:record).filter_map(&:record).select do |record|
      shown_in?(record, organization)
    end
  end

  # An attachment is as public as the record it is attached to. Who can see that
  # record is checked by the private download.
  def self.published?(record)
    !record.is_a?(Decidim::Attachment) || DecidimCfjContentReferencesScope.published_and_not_hidden?(record.attached_to)
  end

  # The image of a variant is shown as the blob it was made from. Saving
  # content rendered with a processed variant stores the image of the variant.
  def self.source_of(blob)
    blob.attachments.find_by(record_type: "ActiveStorage::VariantRecord")&.record&.blob || blob
  end

  # A record whose owner cannot be resolved is not shown. When the organization
  # is not known, only a private download is, as it checks the permission.
  def self.shown_in?(record, organization)
    return false if record.is_a?(Decidim::Attachment) && space_of(record.attached_to).nil?

    owner = record.organization
    return false if owner.blank?
    return record.is_a?(Decidim::Attachment) && record.private_download_required? if organization.nil?

    owner == organization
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

  # The editor gets URLs that BlobParser turns back into the same references
  # when the content is saved.
  def render(options = nil)
    @cfj_editor = Current.editor || (options.is_a?(Hash) && options[:editor].present?)
    super
  end

  protected

  def blob_url(blob, variation = nil)
    @cfj_blob_records ||= {}
    key = blob.try(:id)
    @cfj_blob_records[key] = DecidimCfjBlobRendererScope.published_record_for(blob, Current.organization) unless @cfj_blob_records.has_key?(key)
    record = @cfj_blob_records[key]
    raise Hidden unless record
    return record.url if record.is_a?(Decidim::Attachment) && record.private_download_required?

    # The variation comes from the content, so apply only the transformations
    # that DecidimCfjBlobVariation allows, or show the blob as it is.
    variation = DecidimCfjBlobVariation.normalize_hash(variation) if variation
    variation = nil unless blob.try(:variable?)
    # The URL of a processed variant is the one of its image, which is saved
    # as that image, without the blob it was made from and the variation.
    return editor_blob_url(blob, variation) if @cfj_editor

    super
  end

  # A Rails URL that is valid as long as the storage URL it replaces. The
  # lifetime configured for Rails URLs can be shorter than an editing session.
  def editor_blob_url(blob, variation)
    options = { only_path: true, expires_in: ActiveStorage.service_urls_expire_in }
    return routes.rails_blob_url(blob, **options) unless variation

    routes.rails_representation_url(blob.variant(variation), **options)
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

# The content of a plain text area is saved like the one of the editor.
module DecidimCfjBlobRendererEditorPlainLocales
  def plain_locales(data, all_locales)
    DecidimCfjBlobRendererScope.for_editor { super }
  end
end

Rails.application.config.middleware.use DecidimCfjBlobRendererScope::Middleware

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::BlobRenderer.prepend(DecidimCfjBlobRendererScope)
  Decidim::ResourcePresenter.prepend(DecidimCfjBlobRendererEditorPlainLocales)
end
