# frozen_string_literal: true

require "rails_helper"

RSpec.describe OdtUnsafeEntryGuard do
  subject(:converter) { Decidim::Proposals::OdtToMarkdown.new(doc) }

  let(:entries) { [["mimetype", "application/vnd.oasis.opendocument.text"], ["content.xml", "<office/>"]] }
  let(:symlink_entries) { [] }
  let(:doc) do
    Zip::OutputStream.write_buffer do |zos|
      entries.each do |name, body|
        zos.put_next_entry(name)
        zos.write(body)
      end
      symlink_entries.each do |name, target|
        entry = Zip::Entry.new("", name, "", "", 0, 0, Zip::Entry::STORED)
        entry.external_file_attributes = 0o120777 << 16
        entry.instance_variable_set(:@ftype, :symlink)
        zos.put_next_entry(entry)
        zos.write(target)
      end
    end.string
  end

  before do
    allow(Doc2Text::Odt::Document).to receive(:parse_and_save)
  end

  context "with ordinary entries" do
    it "hands the document to doc2text" do
      converter.to_md

      expect(Doc2Text::Odt::Document).to have_received(:parse_and_save)
    end
  end

  context "with an entry that climbs out of the unpack directory" do
    let(:entries) { [["mimetype", "x"], ["../../escaped.txt", "x"]] }

    it "raises before doc2text is called" do
      expect { converter.to_md }.to raise_error(described_class::UnsafeEntry, /escaped\.txt/)
      expect(Doc2Text::Odt::Document).not_to have_received(:parse_and_save)
    end
  end

  context "with a symlink entry" do
    let(:symlink_entries) { [["link", "/etc"]] }

    it "raises before doc2text is called" do
      expect { converter.to_md }.to raise_error(described_class::UnsafeEntry, /link/)
      expect(Doc2Text::Odt::Document).not_to have_received(:parse_and_save)
    end
  end

  context "when the document is not a zip archive" do
    let(:doc) { "not a zip" }

    it "raises without calling doc2text" do
      expect { converter.to_md }.to raise_error(StandardError)
      expect(Doc2Text::Odt::Document).not_to have_received(:parse_and_save)
    end
  end
end
