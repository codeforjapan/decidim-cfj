# frozen_string_literal: true

require "rails_helper"
require_relative "../../../../lib/decidim/cfj/blob_reference_relinker"

RSpec.describe Decidim::Cfj::BlobReferenceRelinker do
  subject(:relinker) { described_class.new(output: StringIO.new) }

  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let!(:admin) { create(:user, :admin, :confirmed, organization:) }
  let(:other_image) { create(:editor_image, organization: other_organization) }
  let(:own_image) { create(:editor_image, organization:) }
  let(:variation) { Base64.strict_encode64({ resize_to_fit: [100, 100] }.to_json) }
  let(:description) do
    %(<p><img src="#{other_image.file.blob.to_global_id}/#{variation}"></p><p><img src="#{own_image.file.blob.to_global_id}"></p>)
  end
  let!(:process) { create(:participatory_process, organization:, description: { en: description }) }

  def stored_description
    process.reload.read_attribute(:description)["en"]
  end

  it "finds only the reference that is not shown in the organization" do
    expect(relinker.references.map { |ref| [ref.record, ref.column, ref.blob] }).to eq([[process, "description", other_image.file.blob]])
  end

  context "without applying" do
    it "changes nothing" do
      expect { relinker.run }.not_to change(Decidim::EditorImage, :count)
      expect(stored_description).to eq(description)
    end
  end

  context "when applying" do
    before { relinker.run(apply: true) }

    let(:copy) { Decidim::EditorImage.where(organization:).where.not(id: own_image.id).sole }

    it "copies the image into the organization" do
      expect(copy.author).to eq(admin)
      expect(copy.file.blob).not_to eq(other_image.file.blob)
      expect(copy.file.blob.download).to eq(other_image.file.blob.download)
    end

    it "relinks the reference and keeps the variation" do
      expect(stored_description).to include("#{copy.file.blob.to_global_id}/#{variation}")
      expect(stored_description).not_to include(other_image.file.blob.to_global_id.to_s)
      expect(stored_description).to include(own_image.file.blob.to_global_id.to_s)
    end

    it "leaves the original image" do
      expect(other_image.reload.file.blob).to be_persisted
    end

    it "has nothing left to relink" do
      expect(described_class.new(output: StringIO.new).references).to be_empty
    end
  end

  context "when the blob is not an editor image" do
    let(:other_image) { create(:editor_image, organization: other_organization) }
    let(:private_blob) { ActiveStorage::Blob.create_and_upload!(io: StringIO.new("secret"), filename: "export.zip") }
    let(:description) { %(<p><img src="#{private_blob.to_global_id}"></p>) }

    it "does not copy it" do
      expect { relinker.run(apply: true) }.not_to change(Decidim::EditorImage, :count)
      expect(stored_description).to eq(description)
    end
  end

  context "when another blob ID starts with the same digits" do
    let(:description) { %(<p><img src="#{other_image.file.blob.to_global_id}"></p><p>gid://decidim-app/ActiveStorage::Blob/#{other_image.file.blob.id}9999</p>) }

    it "relinks only the exact ID" do
      relinker.run(apply: true)

      expect(stored_description).to include("ActiveStorage::Blob/#{other_image.file.blob.id}9999")
    end
  end
end
