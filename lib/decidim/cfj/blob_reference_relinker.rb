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
      # BlobRenderer が URL にする形と同じ
      GID_PATTERN = %r{gid://[\w-]+/ActiveStorage::Blob/(\d+)}
      # 組織を持たないレコードから、組織を持つレコードへたどる
      OWNER_METHODS = [:participatory_space, :component, :questionnaire_for, :questionnaire, :meeting, :agenda, :result, :root_commentable].freeze

      Reference = Struct.new(:record, :column, :blob, :organization)

      def initialize(output: $stdout)
        @output = output
      end

      def references
        @references ||= models.flat_map do |model|
          columns(model).flat_map { |column| references_in(model, column) }
        end
      end

      # 本文の gid は参加者も書けるので、書き込むのは一覧を確かめて only に挙げたレコードだけにする。
      def run(apply: false, only: nil)
        raise ArgumentError, "APPLY needs ONLY (the records to relink, e.g. Decidim::Blogs::Post#1)" if apply && only.nil?

        log "mode=#{apply ? "apply" : "dry-run"} references=#{references.size}"
        failures = targets(apply ? only : nil).group_by { |ref| [ref.blob, ref.organization] }.count do |(blob, organization), refs|
          !process(blob, organization, refs, apply:)
        end
        log "failures=#{failures}"
        failures.zero?
      end

      private

      def process(blob, organization, refs, apply:)
        refs.each { |ref| log "reference #{describe(ref)} organization=#{organization.id} author=#{author_of(ref.record)}" }
        apply ? relink_all(blob, organization, refs) : check(blob, organization)
        true
      rescue StandardError => e
        log "failed blob=#{blob.id} organization=#{organization.id} (#{e.class}: #{e.message})"
        false
      end

      def targets(only)
        skipped, relinkable = references.partition do |ref|
          DecidimCfjBlobRendererScope.source_of(ref.blob).attachments.where(record_type: EDITOR_IMAGE_TYPES).none?
        end
        skipped.each { |ref| log "skipped #{describe(ref)} (not an editor image)" }
        return relinkable unless only

        not_listed, listed = relinkable.partition { |ref| only.exclude?(key(ref)) }
        not_listed.each { |ref| log "not listed #{describe(ref)}" }
        listed
      end

      def log(message)
        @output.puts(message)
      end

      def key(ref)
        "#{ref.record.class.name}##{ref.record.id}"
      end

      def author_of(record)
        # 提案などの共著のリソースは creator_author が作者
        author = record.try(:author) || record.try(:decidim_author) || record.try(:creator_author)
        return "none" unless author

        admin = author.try(:admin?) ? " admin" : ""
        "#{author.class.name}##{author.id}#{admin}"
      end

      def describe(ref)
        "#{ref.record.class.name}##{ref.record.id}.#{ref.column} blob=#{ref.blob.id}"
      end

      def models
        Rails.application.eager_load!
        ActiveRecord::Base.descendants
                          .reject(&:abstract_class?)
                          .select { |model| model == model.base_class && model.table_exists? && SKIPPED_TABLES.exclude?(model.table_name) }
                          .group_by(&:table_name)
                          .map { |_, same_table| same_table.min_by { |model| [model.name.to_s.start_with?("Decidim::") ? 0 : 1, model.ancestors.size] } }
      end

      def columns(model)
        model.columns.select { |column| COLUMN_TYPES.include?(column.type) }.map(&:name)
      end

      def references_in(model, column)
        quoted = model.connection.quote_column_name(column)
        model.unscoped.where("#{quoted}::text ~ 'gid://[A-Za-z0-9_-]+/ActiveStorage::Blob/[0-9]'").find_each.flat_map do |record|
          organization = begin
            organization_of(record)
          rescue StandardError => e
            log "unresolved #{model.name}##{record.id}.#{column} (#{e.class})"
            next []
          end
          if organization.nil?
            log "unresolved #{model.name}##{record.id}.#{column} (organization not found)"
            next []
          end

          blob_ids(record.read_attribute_before_type_cast(column)).filter_map do |blob_id|
            blob = ActiveStorage::Blob.find_by(id: blob_id)
            next if blob.nil? || DecidimCfjBlobRendererScope.record_for(blob, organization)

            Reference.new(record, column, blob, organization)
          end
        end
      end

      def blob_ids(value)
        value.to_s.scan(GID_PATTERN).flatten.map(&:to_i).uniq
      end

      def organization_of(record, depth = 0)
        return record if record.is_a?(Decidim::Organization)
        return if record.nil? || depth > 3

        organization = record.try(:organization)
        return organization if organization.is_a?(Decidim::Organization)

        OWNER_METHODS.each do |method|
          owner = record.try(method)
          next if owner.nil? || owner == record

          organization = organization_of(owner, depth + 1)
          return organization if organization
        end
        nil
      end

      def author_for(organization)
        Decidim::User.where(organization:, admin: true, deleted_at: nil, blocked: false).order(:id).first
      end

      def check(blob, organization)
        image = Decidim::EditorImage.new(organization:, author: author_for(organization))
        image.file.attach(io: StringIO.new(blob.download), filename: blob.filename.to_s, content_type: blob.content_type)
        log "image blob=#{blob.id} organization=#{organization.id} author=#{image.author&.id} valid=#{image.valid?} #{image.errors.full_messages.join("; ")}"
      end

      # ファイルを先にアップロードしてから、画像と本文をまとめて書き込む。
      # 書き込みに失敗したときは、アップロードした blob を削除する。
      def relink_all(blob, organization, refs)
        new_blob = ActiveRecord::Base.transaction do
          ActiveStorage::Blob.create_and_upload!(io: StringIO.new(blob.download), filename: blob.filename.to_s, content_type: blob.content_type)
        end
        image = begin
          ActiveRecord::Base.transaction do
            Decidim::EditorImage.create!(organization:, author: author_for(organization), file: new_blob).tap do
              refs.each { |ref| relink(ref, new_blob) }
            end
          end
        rescue StandardError
          new_blob.purge
          raise
        end
        refs.each { |ref| log "relinked #{describe(ref)} -> blob=#{new_blob.id} editor_image=#{image.id}" }
      end

      def relink(ref, new_blob)
        record = ref.record.class.unscoped.lock.find(ref.record.id)
        pattern = %r{gid://[\w-]+/ActiveStorage::Blob/#{ref.blob.id}(?!\d)}
        before = record.read_attribute(ref.column)
        after = replace_in(before) { |text| text.gsub(pattern, new_blob.to_global_id.to_s) }
        raise "nothing to relink in #{describe(ref)}" if after == before

        # 更新日時・変更履歴・通知を動かさない
        record.update_columns(ref.column => after) # rubocop:disable Rails/SkipsModelValidations
      end

      def replace_in(value, &)
        case value
        when Hash then value.transform_values { |inner| replace_in(inner, &) }
        when Array then value.map { |inner| replace_in(inner, &) }
        when String then yield(value)
        else value
        end
      end
    end
  end
end
