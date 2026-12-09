# frozen_string_literal: true

require "rails_helper"
require "rake"
require "decidim/forms/test/factories"
require "decidim/comments/test/factories"
require "decidim/decidim_awesome/test/factories"
require_relative "../../../../lib/decidim/cfj/blob_reference_relinker"

RSpec.describe Decidim::Cfj::BlobReferenceRelinker do
  subject(:relinker) { described_class.new(output:) }

  let(:output) { StringIO.new }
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

  def apply_all(target = relinker)
    target.run(apply: true, only: target.references.map { |ref| "#{ref.record.class.name}##{ref.record.id}" })
  end

  def copies_in(org)
    Decidim::EditorImage.where(organization: org).where.not(id: own_image.id)
  end

  it "finds only the reference that is not shown in the organization" do
    expect(relinker.references.map { |ref| [ref.record, ref.column, ref.blob] }).to eq([[process, "description", other_image.file.blob]])
  end

  context "without applying" do
    it "changes nothing" do
      other_image && own_image
      expect { relinker.run }.not_to(change { [Decidim::EditorImage.count, ActiveStorage::Blob.count, ActiveStorage::Attachment.count] })
      expect(stored_description).to eq(description)
    end
  end

  context "when applying" do
    before { apply_all }

    let(:copy) { copies_in(organization).sole }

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
      expect(other_image.reload.file).to be_attached
      expect(other_image.file.blob.download).to be_present
    end

    it "logs the new image" do
      expect(output.string).to include("relinked Decidim::ParticipatoryProcess##{process.id}.description blob=#{other_image.file.blob.id} -> blob=#{copy.file.blob.id} editor_image=#{copy.id}")
    end

    it "reports no failure" do
      expect(apply_all(described_class.new(output:))).to be(true)
      expect(output.string).to include("failures=0")
    end

    it "has nothing left to relink" do
      expect(described_class.new(output: StringIO.new).references).to be_empty
    end
  end

  context "when applying without the list of records" do
    it "refuses and changes nothing" do
      other_image && own_image
      expect { relinker.run(apply: true) }.to raise_error(ArgumentError)
      expect(copies_in(organization)).to be_empty
      expect(stored_description).to eq(description)
    end
  end

  context "when a participant wrote the reference" do
    let!(:proposal) do
      create(:proposal, component: create(:proposal_component, participatory_space: process), body: { en: %(<img src="#{other_image.file.blob.to_global_id}">) })
    end

    it "shows who wrote it" do
      relinker.run

      expect(output.string).to include("reference Decidim::Proposals::Proposal##{proposal.id}.body blob=#{other_image.file.blob.id} organization=#{organization.id} author=Decidim::User##{proposal.creator_author.id}")
    end

    it "relinks only the records in the list" do
      relinker.run(apply: true, only: ["Decidim::ParticipatoryProcess##{process.id}"])

      expect(stored_description).to include(copies_in(organization).sole.file.blob.to_global_id.to_s)
      expect(proposal.reload.body["en"]).to include(other_image.file.blob.to_global_id.to_s)
      expect(output.string).to include("not listed Decidim::Proposals::Proposal##{proposal.id}.body")
    end
  end

  context "when the upload fails" do
    it "leaves the content and creates no image" do
      other_image && own_image
      allow(ActiveStorage::Blob).to receive(:create_and_upload!).and_raise(ActiveStorage::IntegrityError)

      apply_all

      expect(copies_in(organization)).to be_empty
      expect(stored_description).to eq(description)
      expect(output.string).to include("failed blob=#{other_image.file.blob.id} organization=#{organization.id} (ActiveStorage::IntegrityError")
    end
  end

  context "when the organization has no admin to own the copy" do
    before do
      other_image && own_image
      Decidim::User.where(organization:).update_all(admin: false) # rubocop:disable Rails/SkipsModelValidations
    end

    it "leaves the content and no blob" do
      expect { apply_all }.not_to(change { [Decidim::EditorImage.count, ActiveStorage::Blob.count] })
      expect(stored_description).to eq(description)
      expect(output.string).to include("failed blob=#{other_image.file.blob.id} organization=#{organization.id} (ActiveRecord::RecordInvalid")
    end

    it "reports the failure" do
      expect(apply_all).to be(false)
      expect(output.string).to include("failures=1")
    end
  end

  context "when the file of an image is missing" do
    let(:later_image) { create(:editor_image, organization: other_organization) }
    let(:later_description) { %(<p><img src="#{later_image.file.blob.to_global_id}"></p>) }
    let!(:later_process) { create(:participatory_process, organization:, description: { en: later_description }) }

    before do
      other_image.file.blob.service.delete(other_image.file.blob.key)
      apply ? apply_all : relinker.run
    end

    context "without applying" do
      let(:apply) { false }

      it "logs the failure and checks the images that follow" do
        expect(output.string).to include("failed blob=#{other_image.file.blob.id} organization=#{organization.id} (ActiveStorage::FileNotFoundError")
        expect(output.string).to include("image blob=#{later_image.file.blob.id} organization=#{organization.id}")
      end
    end

    context "when applying" do
      let(:apply) { true }

      it "logs the failure and leaves the content" do
        expect(output.string).to include("failed blob=#{other_image.file.blob.id} organization=#{organization.id} (ActiveStorage::FileNotFoundError")
        expect(stored_description).to eq(description)
      end

      it "relinks the references that follow" do
        expect(later_process.reload.read_attribute(:description)["en"]).not_to eq(later_description)
        expect(output.string).to include("relinked Decidim::ParticipatoryProcess##{later_process.id}.description blob=#{later_image.file.blob.id}")
      end
    end
  end

  context "when the blob is not an editor image" do
    let(:private_blob) { ActiveStorage::Blob.create_and_upload!(io: StringIO.new("secret"), filename: "export.zip") }
    let(:description) { %(<p><img src="#{private_blob.to_global_id}"></p>) }

    it "does not copy it" do
      expect { apply_all }.not_to change(Decidim::EditorImage, :count)
      expect(stored_description).to eq(description)
      expect(output.string).to include("skipped Decidim::ParticipatoryProcess##{process.id}.description blob=#{private_blob.id}")
    end
  end

  context "when the blob is the image of a variant of an editor image" do
    let(:variant_blob) { other_image.file.blob.variant(resize_to_fit: [100, 100]).processed.image.blob }
    let(:description) { %(<p><img src="#{variant_blob.to_global_id}"></p>) }

    it "copies it as an editor image" do
      apply_all

      copy = Decidim::EditorImage.where(organization:).sole
      expect(copy.file.blob.download).to eq(variant_blob.download)
      expect(stored_description).to eq(%(<p><img src="#{copy.file.blob.to_global_id}"></p>))
    end
  end

  context "when the image is an Awesome editor image" do
    let(:other_image) { create(:awesome_editor_image, organization: other_organization) }

    it "copies it as an editor image" do
      apply_all

      expect(stored_description).to include(copies_in(organization).sole.file.blob.to_global_id.to_s)
    end
  end

  context "when two organizations use the same image" do
    let(:third_organization) { create(:organization) }
    let!(:third_admin) { create(:user, :admin, :confirmed, organization: third_organization) }
    let!(:third_process) { create(:participatory_process, organization: third_organization, description: { en: %(<img src="#{other_image.file.blob.to_global_id}">) }) }

    it "copies it into each organization" do
      apply_all

      expect(stored_description).to include(copies_in(organization).sole.file.blob.to_global_id.to_s)
      expect(third_process.reload.description["en"]).to include(copies_in(third_organization).sole.file.blob.to_global_id.to_s)
    end
  end

  context "when another blob ID starts with the same digits" do
    let(:description) { %(<p><img src="#{other_image.file.blob.to_global_id}"></p><p>gid://decidim-app/ActiveStorage::Blob/#{other_image.file.blob.id}9999</p>) }

    it "relinks only the exact ID" do
      apply_all

      expect(stored_description).to include("ActiveStorage::Blob/#{other_image.file.blob.id}9999")
    end
  end

  context "when the content is in records without an organization of their own" do
    let(:description) { "" }
    let(:html) { %(<img src="#{other_image.file.blob.to_global_id}">) }

    it "finds the organization itself" do
      organization.update_columns(description: { en: html }) # rubocop:disable Rails/SkipsModelValidations

      expect(relinker.references.map(&:record)).to eq([organization])
    end

    it "finds a questionnaire through what it belongs to" do
      questionnaire = create(:questionnaire, questionnaire_for: process, description: { en: html })

      expect(relinker.references.map { |ref| [ref.record, ref.organization] }).to eq([[questionnaire, organization]])
    end

    it "finds comments when the rake tasks are loaded" do
      # 二重に読み込むと、同じタスクが 2 回動くようになる
      Rails.application.load_tasks unless Rake::Task.task_defined?("decidim:cfj:relink_blob_references")
      comment = create(:comment, commentable: create(:dummy_resource, component: create(:dummy_component, participatory_space: process)), body: { en: html })

      expect(relinker.references.map(&:record)).to eq([comment])
    end

    it "logs a record whose organization cannot be found" do
      process.update_columns(description: { en: html }) # rubocop:disable Rails/SkipsModelValidations
      allow_any_instance_of(Decidim::ParticipatoryProcess).to receive(:organization).and_raise(ActiveRecord::RecordNotFound) # rubocop:disable RSpec/AnyInstance

      expect(relinker.references).to be_empty
      expect(output.string).to include("unresolved Decidim::ParticipatoryProcess##{process.id}.description (ActiveRecord::RecordNotFound)")
    end
  end
end
