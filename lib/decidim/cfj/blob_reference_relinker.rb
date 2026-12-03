# frozen_string_literal: true

module Decidim
  module Cfj
    # 本文中の blob の参照のうち、本文の組織では表示されない他の組織のエディター画像を、
    # その組織のエディター画像として複製し、参照を付け替える。元の画像には触らない。
    # エディター画像でない blob（添付ファイル・エクスポートなど）は複製せず、表示するだけにする。
    class BlobReferenceRelinker
      SKIPPED_TABLES = %w(versions decidim_action_logs decidim_notifications decidim_awesome_paper_trail_versions).freeze
      COLUMN_TYPES = [:text, :string, :jsonb, :json].freeze
      EDITOR_IMAGE_TYPES = %w(Decidim::EditorImage Decidim::DecidimAwesome::EditorImage).freeze

      Reference = Struct.new(:record, :column, :blob, :organization)

      def initialize(output: $stdout)
        @output = output
      end

      def references
        @references ||= models.flat_map do |model|
          columns(model).flat_map { |column| references_in(model, column) }
        end
      end

      def run(apply: false)
        log "mode=#{apply ? "apply" : "dry-run"} references=#{references.size}"
        skipped, relinkable = references.partition { |ref| ref.blob.attachments.where(record_type: EDITOR_IMAGE_TYPES).none? }
        skipped.each { |ref| log "skipped #{ref.record.class.name}##{ref.record.id}.#{ref.column} blob=#{ref.blob.id} (not an editor image)" }
        relinkable.group_by { |ref| [ref.blob, ref.organization] }.each do |(blob, organization), refs|
          image = build_image(blob, organization)
          log "image blob=#{blob.id} organization=#{organization.id} author=#{image.author&.id} valid=#{image.valid?} #{image.errors.full_messages.join("; ")}"
          next unless apply

          ActiveRecord::Base.transaction do
            image.save!
            refs.each { |ref| relink(ref, image.file.blob) }
          end
        end
      end

      private

      def log(message)
        @output.puts(message)
      end

      def models
        Rails.application.eager_load!
        ActiveRecord::Base.descendants
                          .reject(&:abstract_class?)
                          .select { |model| model.table_exists? && SKIPPED_TABLES.exclude?(model.table_name) }
                          .group_by(&:table_name)
                          .map { |_, same_table| same_table.min_by { |model| model.ancestors.size } }
      end

      def columns(model)
        model.columns.select { |column| COLUMN_TYPES.include?(column.type) }.map(&:name)
      end

      def references_in(model, column)
        quoted = model.connection.quote_column_name(column)
        model.unscoped.where("#{quoted}::text ~ 'ActiveStorage::Blob/[0-9]'").find_each.flat_map do |record|
          organization = organization_of(record)
          blob_ids(record.read_attribute_before_type_cast(column)).filter_map do |blob_id|
            blob = ActiveStorage::Blob.find_by(id: blob_id)
            next if blob.nil? || organization.nil?
            next if DecidimCfjBlobRendererScope.record_for(blob, organization)

            Reference.new(record, column, blob, organization)
          end
        end
      end

      def blob_ids(value)
        value.to_s.scan(%r{ActiveStorage::Blob/(\d+)}).flatten.map(&:to_i).uniq
      end

      def organization_of(record)
        record.try(:organization) || record.try(:participatory_space).try(:organization) || record.try(:component).try(:organization)
      end

      def build_image(blob, organization)
        author = Decidim::User.where(organization:, admin: true).order(:id).first
        Decidim::EditorImage.new(organization:, author:).tap do |image|
          image.file.attach(io: StringIO.new(blob.download), filename: blob.filename.to_s, content_type: blob.content_type)
        end
      end

      def relink(ref, new_blob)
        pattern = %r{gid://[^/"'\s<>]+/ActiveStorage::Blob/#{ref.blob.id}(?!\d)}
        new_gid = new_blob.to_global_id.to_s
        value = replace_in(ref.record.read_attribute(ref.column)) { |text| text.gsub(pattern, new_gid) }
        # 更新日時・変更履歴・通知を動かさない
        ref.record.update_columns(ref.column => value) # rubocop:disable Rails/SkipsModelValidations
        log "relinked #{ref.record.class.name}##{ref.record.id}.#{ref.column} blob=#{ref.blob.id} -> #{new_blob.id}"
      end

      def replace_in(value, &)
        case value
        when Hash then value.transform_values { |inner| replace_in(inner, &) }
        when String then yield(value)
        else value
        end
      end
    end
  end
end
