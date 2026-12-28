# frozen_string_literal: true

require "rails_helper"
require "decidim/decidim_awesome/test/factories"
require "decidim/forms/test/factories"

RSpec.describe "BlobRenderer scope" do
  subject(:rendered) { Decidim::ContentRenderers::BlobRenderer.new(source).render }

  let(:source) { "See #{blob.to_global_id}" }

  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let(:current_organization) { organization }
  let(:pdf) { Decidim::Dev.test_file("Exampledocument.pdf", "application/pdf") }

  before do
    ActiveStorage::Current.url_options = { host: organization.host }
    DecidimCfjBlobRendererScope::Current.organization = current_organization
  end

  after do
    DecidimCfjBlobRendererScope::Current.reset
    ActiveStorage::Current.reset
  end

  def editor_image_blob(org)
    create(:editor_image, organization: org).file.blob
  end

  def verification_attachment_blob(org)
    blob = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("document"), filename: "id-document.pdf", content_type: "application/pdf")
    user = create(:user, :confirmed, organization: org)
    authorization = Decidim::Authorization.create!(user:, name: "id_documents", unique_id: SecureRandom.hex(4))
    authorization.verification_attachment.attach(blob)
    blob
  end

  def attachment_blob(org, restricted: false)
    process = create(:participatory_process, *(restricted ? [:restricted] : []), organization: org)
    Decidim::Attachment.create!(attached_to: process, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
  end

  context "with an editor image of the current organization" do
    let(:blob) { editor_image_blob(organization) }

    it { is_expected.to include("/rails/active_storage/") }
  end

  context "with an attachment of the current organization" do
    let(:blob) { attachment_blob(organization) }

    it { is_expected.to include("/rails/active_storage/") }
  end

  context "with an editor image of another organization" do
    let(:blob) { editor_image_blob(other_organization) }

    it { is_expected.to eq(source) }
  end

  context "with an attachment of another organization" do
    let(:blob) { attachment_blob(other_organization) }

    it { is_expected.to eq(source) }
  end

  context "with an attachment of a restricted space of the current organization" do
    let(:blob) { attachment_blob(organization, restricted: true) }

    it "links to the private download that checks the permission" do
      expect(rendered).to include("/private_downloads/")
      expect(rendered).not_to include("/rails/active_storage/")
    end
  end

  context "with an attachment of a proposal" do
    let(:process) { create(:participatory_process, organization:) }
    let(:component) { create(:proposal_component, participatory_space: process) }
    let(:proposal) { create(:proposal, component:) }
    let(:blob) { proposal_attachment.file.blob }
    let(:proposal_attachment) do
      Decidim::Attachment.create!(attached_to: proposal, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf")
    end

    it { is_expected.to include("/rails/active_storage/") }

    context "when the proposal is not published" do
      let(:proposal) { create(:proposal, :unpublished, component:) }

      it { is_expected.to eq(source) }

      it "keeps the GlobalID in the editor" do
        expect(Decidim::ContentRenderers::BlobRenderer.new(source).render(editor: true)).to eq(source)
      end

      it "is still found as a record of the organization" do
        expect(DecidimCfjBlobRendererScope.record_for(blob, organization)).to eq(proposal_attachment)
      end

      context "when the blob is also attached to a published proposal" do
        before { Decidim::Attachment.create!(attached_to: create(:proposal, component:), title: { en: "Doc" }, description: { en: "Doc" }, file: blob, content_type: "application/pdf") }

        it { is_expected.to include("/rails/active_storage/") }
      end
    end

    context "when the proposal is hidden" do
      before { create(:moderation, reportable: proposal, hidden_at: Time.current) }

      it { is_expected.to eq(source) }
    end

    context "when the component is not published" do
      let(:component) { create(:proposal_component, :unpublished, participatory_space: process) }

      it { is_expected.to eq(source) }
    end

    context "when the space is not published" do
      let(:process) { create(:participatory_process, :unpublished, organization:) }

      it { is_expected.to eq(source) }
    end

    context "when the space is restricted and the proposal is not published" do
      let(:process) { create(:participatory_process, :restricted, organization:) }
      let(:proposal) { create(:proposal, :unpublished, component:) }

      it { is_expected.to eq(source) }
    end
  end

  context "with a verification attachment" do
    let(:blob) { verification_attachment_blob(organization) }

    it { is_expected.to eq(source) }
  end

  context "with a variation of an editor image of another organization" do
    let(:source) { "See #{blob.to_global_id}/#{Base64.strict_encode64({ resize_to_fit: [100, 100] }.to_json)}" }

    let(:blob) { editor_image_blob(other_organization) }

    it { is_expected.to eq(source) }
  end

  context "with the GID in an attribute" do
    let(:source) { %(<img src="#{blob.to_global_id}">) }

    context "when the blob is an editor image of the current organization" do
      let(:blob) { editor_image_blob(organization) }

      it { is_expected.to include("/rails/active_storage/") }
    end

    context "when the blob is an editor image of another organization" do
      let(:blob) { editor_image_blob(other_organization) }

      it { is_expected.to eq(source) }
    end
  end

  context "with a variation of an editor image of the current organization" do
    let(:source) { "See #{blob.to_global_id}/#{Base64.strict_encode64({ resize_to_fit: [100, 100] }.to_json)}" }

    let(:blob) { editor_image_blob(organization) }

    it { is_expected.to include("/rails/active_storage/representations/") }
  end

  context "with a variation that DecidimCfjBlobVariation does not allow" do
    let(:source) { "See #{blob.to_global_id}/#{Base64.strict_encode64(variation.to_json)}" }
    let(:blob) { editor_image_blob(organization) }

    {
      "an unsafe transformation" => { "instance_eval" => "1", "format" => "png" },
      "an unsupported format" => { format: "html" },
      "an oversized dimension" => { resize_to_limit: [100, 99_999] },
      "an incomplete resize_and_pad dimension" => { resize_and_pad: [100, nil] }
    }.each do |description, unsafe|
      context "with #{description}" do
        let(:variation) { unsafe }

        it "shows the blob as it is" do
          expect(rendered).to include("/rails/active_storage/disk/").and include(blob.filename.to_s)
          expect(rendered).not_to include("/rails/active_storage/representations/")
        end
      end
    end
  end

  context "with a variation that is valid JSON but not a hash" do
    let(:source) { "See #{blob.to_global_id}/#{Base64.strict_encode64(ActiveSupport::JSON.encode("abc"))}" }
    let(:blob) { editor_image_blob(organization) }

    it "shows the blob as it is" do
      expect(rendered).to include("/rails/active_storage/disk/").and include(blob.filename.to_s)
      expect(rendered).not_to include("/rails/active_storage/representations/")
    end
  end

  context "with a variation of a blob that is not an image" do
    let(:source) { "See #{blob.to_global_id}/#{Base64.strict_encode64({ format: "png", resize_to_limit: [100, 100] }.to_json)}" }
    let(:blob) { attachment_blob(organization) }

    it "shows the blob as it is" do
      expect(rendered).to include("/rails/active_storage/disk/").and include(blob.filename.to_s)
      expect(rendered).not_to include("/rails/active_storage/representations/")
    end
  end

  context "with the image of a processed variant of an editor image" do
    let(:blob) { create(:editor_image, organization: image_organization).file.blob.variant(resize_to_fit: [100, 100]).processed.image.blob }

    context "when the editor image belongs to the current organization" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end

    context "when the editor image belongs to another organization" do
      let(:image_organization) { other_organization }

      it { is_expected.to eq(source) }
    end
  end

  context "with a variation whose variant is processed" do
    subject(:rendered) { Decidim::ContentRenderers::BlobRenderer.new(saved).render }

    let(:blob) { create(:editor_image, organization:).file.blob }
    let(:variation) { { resize_to_fit: [100, 100] } }
    let(:content) { %(<img src="#{blob.to_global_id}/#{Base64.strict_encode64(variation.to_json)}">) }
    let(:saved) { Decidim::ContentParsers::BlobParser.new(Decidim::ContentRenderers::BlobRenderer.new(content).render, {}).rewrite }

    before { blob.variant(variation).processed }

    it "is still shown after the rendered content is saved" do
      expect(saved).not_to include(blob.to_global_id.to_s)
      expect(rendered).to include("/rails/active_storage/")
    end
  end

  context "when rendering for the editor" do
    subject(:rendered) { Decidim::ContentRenderers::BlobRenderer.new(source).render(editor: true) }

    let(:saved) { Decidim::ContentParsers::BlobParser.new(rendered, {}).rewrite }
    let(:saved_variation) { ActiveSupport::JSON.decode(Base64.strict_decode64(saved[%r{Blob/\d+/([\w=-]+)}, 1])) }
    let(:blob) { create(:editor_image, organization: image_organization).file.blob }
    let(:image_organization) { organization }
    let(:variation) { { resize_to_fit: [100, 100] } }
    let(:source) { %(<img src="#{blob.to_global_id}">) }

    it "passes a URL that is saved as the same reference" do
      expect(rendered).to include(%(src="/rails/active_storage/blobs/redirect/))
      expect(saved).to eq(source)
    end

    context "when the URLs of the application expire soon" do
      before { allow(ActiveStorage).to receive(:urls_expire_in).and_return(60) }

      it "passes a URL that is saved as the same reference after that time" do
        rendered

        travel_to(10.minutes.from_now) { expect(saved).to eq(source) }
      end
    end

    context "with a variation whose variant is not processed" do
      let(:source) { %(<img src="#{blob.to_global_id}/#{Base64.strict_encode64(variation.to_json)}">) }

      it "passes a URL that is saved as the blob and the variation" do
        expect(rendered).to include(%(src="/rails/active_storage/representations/redirect/))
        expect(saved).to start_with(%(<img src="#{blob.to_global_id}/))
        expect(saved_variation).to include("resize_to_fit" => [100, 100])
      end
    end

    context "with a variation whose variant is processed" do
      let(:source) { %(<img src="#{blob.to_global_id}/#{Base64.strict_encode64(variation.to_json)}">) }

      before { blob.variant(variation).processed }

      it "passes a URL that is saved as the blob and the variation" do
        expect(rendered).to include(%(src="/rails/active_storage/representations/redirect/))
        expect(saved).to start_with(%(<img src="#{blob.to_global_id}/))
        expect(saved_variation).to include("resize_to_fit" => [100, 100])
      end

      it "saves the same reference again" do
        again = Decidim::ContentRenderers::BlobRenderer.new(saved).render(editor: true)

        expect(Decidim::ContentParsers::BlobParser.new(again, {}).rewrite).to eq(saved)
      end
    end

    context "with the image of a processed variant" do
      let(:source) { %(<img src="#{blob.variant(variation).processed.image.blob.to_global_id}">) }

      it "passes a URL that is saved as the same reference" do
        expect(rendered).to include(%(src="/rails/active_storage/blobs/redirect/))
        expect(saved).to eq(source)
      end
    end

    context "with an editor image of another organization" do
      let(:image_organization) { other_organization }

      it { is_expected.to eq(source) }
    end

    context "with an attachment of a restricted space" do
      let(:blob) do
        process = create(:participatory_process, :restricted, organization:)
        Decidim::Attachment.create!(attached_to: process, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
      end
      let(:source) { %(<a href="#{blob.to_global_id}">document</a>) }

      it { is_expected.to include("/private_downloads/") }
    end
  end

  context "with an Awesome editor image" do
    let(:blob) { create(:awesome_editor_image, organization: image_organization).file.blob }

    context "when it belongs to the current organization" do
      let(:image_organization) { organization }

      it { is_expected.to include("/rails/active_storage/") }
    end

    context "when it belongs to another organization" do
      let(:image_organization) { other_organization }

      it { is_expected.to eq(source) }
    end
  end

  context "with an attachment of a proposal in a restricted space" do
    let(:blob) do
      process = create(:participatory_process, :restricted, organization:)
      proposal = create(:proposal, component: create(:proposal_component, participatory_space: process))
      Decidim::Attachment.create!(attached_to: proposal, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
    end

    it { is_expected.to include("/private_downloads/") }
  end

  context "with an attachment that does not belong to a space" do
    let(:process) { create(:participatory_process, organization:) }
    let(:response) { create(:response, questionnaire: create(:questionnaire, questionnaire_for: process)) }
    let(:blob) do
      Decidim::Attachment.create!(attached_to: response, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
    end

    it { is_expected.to eq(source) }

    context "without a current organization" do
      let(:current_organization) { nil }

      it { is_expected.to eq(source) }
    end
  end

  context "with an attachment of a resource in the trash" do
    let(:process) { create(:participatory_process, organization:) }
    let(:component) { create(:proposal_component, participatory_space: process) }
    let(:blob) do
      Decidim::Attachment.create!(attached_to: create(:proposal, component:), title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
    end

    before do
      blob
      allow(Rails.logger).to receive(:warn)
    end

    context "when the component is in the trash" do
      before { component.destroy! }

      it "keeps the GlobalID without a warning" do
        expect(rendered).to eq(source)
        expect(Rails.logger).not_to have_received(:warn)
      end
    end

    context "when the space is in the trash" do
      before { process.destroy! }

      it "keeps the GlobalID without a warning" do
        expect(rendered).to eq(source)
        expect(Rails.logger).not_to have_received(:warn)
      end
    end
  end

  context "with a link to an attachment of the process being edited" do
    subject(:form) do
      Decidim::ParticipatoryProcesses::Admin::ParticipatoryProcessForm.from_model(process).with_context(current_organization: organization, process_id: process.id)
    end

    let(:process) { create(:participatory_process, :unpublished, organization:) }
    let(:blob) do
      Decidim::Attachment.create!(attached_to: process, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
    end
    let(:description) { %(<p><a href="#{blob.to_global_id}">document</a></p>) }

    before { process.update!(description: { en: description }) }

    it "keeps the link when the form is saved" do
      Decidim::ParticipatoryProcesses::Admin::UpdateParticipatoryProcess.call(form, process)

      expect(process.reload.read_attribute(:description)["en"]).to eq(description)
    end
  end

  context "with a link to an attachment of the restricted process being edited" do
    subject(:form) do
      Decidim::ParticipatoryProcesses::Admin::ParticipatoryProcessForm.from_model(process).with_context(current_organization: organization, process_id: process.id)
    end

    let(:process) { create(:participatory_process, :restricted, organization:) }
    let(:blob) do
      Decidim::Attachment.create!(attached_to: process, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf").file.blob
    end
    let(:description) { %(<p><a href="#{blob.to_global_id}">document</a></p>) }

    before { process.update!(description: { en: description }) }

    it "passes the private download to the editor and keeps the GlobalID when the form is saved" do
      expect(form.description["en"]).to include("/private_downloads/")
      Decidim::ParticipatoryProcesses::Admin::UpdateParticipatoryProcess.call(form, process)

      expect(process.reload.read_attribute(:description)["en"]).to eq(description)
    end
  end

  context "with an image of another organization in the process being edited" do
    subject(:form) do
      Decidim::ParticipatoryProcesses::Admin::ParticipatoryProcessForm.from_model(process).with_context(current_organization: organization, process_id: process.id)
    end

    let(:process) { create(:participatory_process, :unpublished, organization:) }
    let(:blob) { editor_image_blob(other_organization) }
    let(:variation) { Base64.strict_encode64({ resize_to_fit: [100, 100] }.to_json) }
    let(:description) { %(<p><img src="#{blob.to_global_id}" alt="one"></p><p><img src="#{blob.to_global_id}/#{variation}" alt="two"></p>) }

    before { process.update!(description: { en: description }) }

    it "passes the GlobalID to the editor without a URL" do
      expect(form.description["en"]).to include(%(src="#{blob.to_global_id}"), %(src="#{blob.to_global_id}/#{variation}"))
      expect(form.description["en"]).not_to include("/rails/active_storage/")
    end

    it "keeps the reference when the form is saved" do
      Decidim::ParticipatoryProcesses::Admin::UpdateParticipatoryProcess.call(form, process)

      expect(process.reload.read_attribute(:description)["en"]).to eq(description)
    end
  end

  context "with a processed variation in the process being edited" do
    subject(:form) do
      Decidim::ParticipatoryProcesses::Admin::ParticipatoryProcessForm.from_model(process).with_context(current_organization: organization, process_id: process.id)
    end

    let(:process) { create(:participatory_process, :unpublished, organization:) }
    let(:blob) { create(:editor_image, organization:).file.blob }
    let(:variation) { { format: "jpeg", resize_to_fit: [100, 100] } }
    let(:description) { %(<p><img src="#{blob.to_global_id}/#{Base64.strict_encode64(variation.to_json)}" alt="one"></p>) }

    before do
      blob.variant(variation).processed
      process.update!(description: { en: description })
    end

    it "passes the representation to the editor and keeps the reference when the form is saved" do
      expect(form.description["en"]).to include(%(src="/rails/active_storage/representations/redirect/))
      expect { Decidim::ParticipatoryProcesses::Admin::UpdateParticipatoryProcess.call(form, process) }.to broadcast(:ok)

      expect(process.reload.read_attribute(:description)["en"]).to eq(description)
    end
  end

  context "with a processed variation in content for a plain text area" do
    subject(:rendered) { Decidim::ResourcePresenter.new(organization).plain_locales({ "en" => source }, false) }

    let(:blob) { create(:editor_image, organization:).file.blob }
    let(:variation) { { format: "jpeg", resize_to_fit: [100, 100] } }
    let(:source) { %(<p><img src="#{blob.to_global_id}/#{Base64.strict_encode64(variation.to_json)}" alt="one"></p>) }

    before { blob.variant(variation).processed }

    it "passes a URL that is saved as the same reference" do
      expect(rendered).to include(%(src="/rails/active_storage/representations/redirect/))
      expect(Decidim::ContentParsers::BlobParser.new(rendered, {}).rewrite).to eq(source)
    end
  end

  context "with an attachment whose owner cannot be resolved" do
    let(:process) { create(:participatory_process, organization:) }
    let(:attachment) do
      Decidim::Attachment.create!(attached_to:, title: { en: "Doc" }, description: { en: "Doc" }, file: pdf, content_type: "application/pdf")
    end
    let(:blob) { attachment.file.blob }

    context "when the class of the owner is gone" do
      let(:attached_to) { process }

      before do
        attachment.update_columns(attached_to_type: "Decidim::Removed::Thing") # rubocop:disable Rails/SkipsModelValidations
        allow(Rails.logger).to receive(:warn)
      end

      it { is_expected.to eq(source) }

      it "logs the record" do
        rendered
        expect(Rails.logger).to have_received(:warn).with("[blob_renderer_scope] Decidim::Attachment##{attachment.id} is not shown (NameError)")
      end

      context "without a current organization" do
        let(:current_organization) { nil }

        it { is_expected.to eq(source) }
      end
    end

    context "when the owner is gone" do
      let(:attached_to) { create(:proposal, component: create(:proposal_component, participatory_space: create(:participatory_process, :restricted, organization:))) }

      before do
        attachment
        attached_to.delete
      end

      it { is_expected.to eq(source) }

      context "without a current organization" do
        let(:current_organization) { nil }

        it { is_expected.to eq(source) }
      end
    end

    context "when the space of the owner is gone" do
      let(:attached_to) { create(:proposal, component: create(:proposal_component, participatory_space: process)) }

      before do
        attachment
        process.delete
      end

      it { is_expected.to eq(source) }
    end
  end

  context "with several blobs in one text" do
    subject(:rendered) do
      Decidim::ContentRenderers::BlobRenderer.new("#{own.to_global_id} #{other.to_global_id} #{own.to_global_id}").render
    end

    let(:own) { editor_image_blob(organization) }
    let(:other) { editor_image_blob(other_organization) }

    it "renders each blob by its own record" do
      expect(rendered.scan("/rails/active_storage/").size).to eq(2)
      expect(rendered).to include(other.to_global_id.to_s)
    end
  end

  context "with a broken variation" do
    let(:blob) { editor_image_blob(organization) }
    let(:source) { "See #{blob.to_global_id}/abc" }

    it { is_expected.to eq(source) }
  end

  context "with a blob that does not exist" do
    let(:source) { "See gid://decidim-app/ActiveStorage::Blob/0" }

    it { is_expected.to eq("See ") }
  end

  context "with a blob that is not attached" do
    let(:blob) { ActiveStorage::Blob.create_and_upload!(io: StringIO.new("data"), filename: "data.txt") }

    it { is_expected.to eq(source) }
  end

  context "without a current organization" do
    let(:current_organization) { nil }

    context "with an editor image" do
      let(:blob) { editor_image_blob(organization) }

      it { is_expected.to eq(source) }
    end

    context "with an attachment of a public space" do
      let(:blob) { attachment_blob(organization) }

      it { is_expected.to eq(source) }
    end

    context "with a verification attachment" do
      let(:blob) { verification_attachment_blob(organization) }

      it { is_expected.to eq(source) }
    end

    context "with an attachment of a restricted space" do
      let(:blob) { attachment_blob(organization, restricted: true) }
      let(:type) { Decidim::Attributes::RichText.new }

      it { is_expected.to eq(source) }

      it "keeps the reference when the content is read and saved" do
        expect(type.serialize(type.cast(source))).to eq(source)
      end
    end
  end

  describe "middleware" do
    it "sets the organization of the request" do
      seen = nil
      app = ->(_env) { seen = DecidimCfjBlobRendererScope::Current.organization }
      DecidimCfjBlobRendererScope::Middleware.new(app).call("decidim.current_organization" => other_organization)
      expect(seen).to eq(other_organization)
    end

    it "is placed after the organization is resolved" do
      middlewares = Rails.application.middleware.map(&:klass)
      expect(middlewares.index(DecidimCfjBlobRendererScope::Middleware)).to be > middlewares.index(Decidim::Middleware::CurrentOrganization)
    end
  end
end
