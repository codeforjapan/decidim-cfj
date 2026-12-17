# frozen_string_literal: true

# Rejects an uploaded .odt that has an entry pointing outside the directory it is unpacked into,
# or a symlink entry, before it reaches doc2text.
#
# The command that calls OdtToMarkdown rescues StandardError and answers :invalid_file.
#
# Removal: delete this file and its spec once participatory text import no longer goes through doc2text.
module OdtUnsafeEntryGuard
  class UnsafeEntry < StandardError; end

  def to_md
    reject_unsafe_entries
    super
  end

  private

  def reject_unsafe_entries
    Zip::File.open_buffer(StringIO.new(@doc.b)) do |zip|
      entry = zip.entries.find { |e| e.symlink? || !e.name_safe? }
      raise UnsafeEntry, "unsafe entry in uploaded document: #{entry.name.inspect}" if entry
    end
  end
end

Rails.application.config.to_prepare do
  Decidim::Proposals::OdtToMarkdown

  Decidim::Proposals::OdtToMarkdown.prepend(OdtUnsafeEntryGuard) unless Decidim::Proposals::OdtToMarkdown.include?(OdtUnsafeEntryGuard)
end
