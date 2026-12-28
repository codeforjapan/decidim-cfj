# frozen_string_literal: true

require "rails_helper"
require "decidim/blogs/test/factories"

# Covers config/initializers/meta_image_url_resolver_override.rb.
RSpec.describe "Meta image of a blog post" do
  let(:organization) { create(:organization) }
  let(:process) { create(:participatory_process, :published, organization:) }
  let(:component) { create(:post_component, :published, participatory_space: process) }
  let(:post_record) { create(:post, :published, component:, body: { en: %(<p>Body</p><img src="#{image_src}">) }) }
  let(:post_path) { "/#{organization.default_locale}/processes/#{process.slug}/f/#{component.id}/posts/#{post_record.id}" }
  let!(:pdf_blob) do
    ActiveStorage::Blob.create_and_upload!(io: StringIO.new("%PDF-1.4"), filename: "document.pdf", content_type: "application/pdf")
  end
  let(:resolved_blob) { Decidim::MetaImageUrlResolver.new(post_record, organization).blob }
  let(:description_blob) { Decidim::MetaImageUrlResolver.new(post_record, organization).send(:blob_from_description) }

  before { host! organization.host }

  context "when an external image file name starts with the ID of another blob" do
    let(:image_src) { "https://images.example.org/#{pdf_blob.id}ba662b76f8a82e18.jpg" }

    it "does not pick the other blob" do
      expect(resolved_blob).not_to eq(pdf_blob)
    end

    it "renders the post" do
      get post_path

      expect(response).to have_http_status(:ok)
    end
  end

  context "when an uploaded image file name starts with the ID of another blob" do
    let(:image_blob) { create_file_blob(filename: "city.jpeg") }
    let(:image_src) do
      image_blob.update!(filename: "#{pdf_blob.id}city.jpeg")
      Rails.application.routes.url_helpers.rails_blob_path(image_blob, only_path: true)
    end

    it "picks the uploaded image" do
      expect(resolved_blob).to eq(image_blob)
    end
  end

  context "when the image is the GlobalID of an attachment that cannot be resized" do
    let(:image_src) do
      Decidim::Attachment.create!(attached_to: process, title: { en: "Doc" }, description: { en: "Doc" },
                                  file: Decidim::Dev.test_file("Exampledocument.pdf", "application/pdf"), content_type: "application/pdf")
                         .file.blob.to_global_id.to_s
    end

    it "does not resolve a meta image" do
      expect(Decidim::MetaImageUrlResolver.new(post_record, organization).resolve).to be_nil
    end

    it "renders the post" do
      get post_path

      expect(response).to have_http_status(:ok)
    end
  end

  context "when the last segment of an external image URL is the ID of another blob" do
    let(:image_blob) { create_file_blob(filename: "city.jpeg") }
    let(:image_src) { "https://images.example.org/photos/#{image_blob.id}" }

    it "does not pick the other blob" do
      expect(resolved_blob).not_to eq(image_blob)
    end
  end

  context "when the image is the GlobalID of an editor image" do
    let(:image_blob) { create(:editor_image, organization:).file.blob }
    let(:image_src) { image_blob.to_global_id.to_s }

    it "picks the blob" do
      expect(resolved_blob).to eq(image_blob)
    end
  end

  context "when the image is the GlobalID of an editor image of another organization" do
    let(:image_blob) { create(:editor_image).file.blob }
    let(:image_src) { image_blob.to_global_id.to_s }

    it "does not pick the blob" do
      expect(description_blob).to be_nil
      expect(resolved_blob).not_to eq(image_blob)
    end
  end

  context "when the image is the GlobalID of a blob that is not an editor image" do
    let(:image_blob) { create_file_blob(filename: "city.jpeg") }
    let(:image_src) { image_blob.to_global_id.to_s }

    it "does not pick the blob" do
      expect(description_blob).to be_nil
      expect(resolved_blob).not_to eq(image_blob)
    end
  end

  context "when the image is the GlobalID of an attachment of a restricted space" do
    let(:image_blob) do
      restricted_process = create(:participatory_process, :restricted, organization:)
      Decidim::Attachment.create!(attached_to: restricted_process, title: { en: "Photo" }, description: { en: "Photo" },
                                  file: Decidim::Dev.test_file("city.jpeg", "image/jpeg"), content_type: "image/jpeg").file.blob
    end
    let(:image_src) { image_blob.to_global_id.to_s }

    it "does not pick the blob" do
      expect(description_blob).to be_nil
    end
  end

  context "when the image is the GlobalID of an attachment of a space that is not published" do
    let(:image_blob) do
      unpublished_process = create(:participatory_process, :unpublished, organization:)
      Decidim::Attachment.create!(attached_to: unpublished_process, title: { en: "Photo" }, description: { en: "Photo" },
                                  file: Decidim::Dev.test_file("city.jpeg", "image/jpeg"), content_type: "image/jpeg").file.blob
    end
    let(:image_src) { image_blob.to_global_id.to_s }

    it "does not pick the blob" do
      expect(description_blob).to be_nil
    end
  end

  ["?a=1", ".jpg", "abc"].each do |suffix|
    context "when the GlobalID of a blob that is not an editor image ends with #{suffix}" do
      let(:image_blob) { create_file_blob(filename: "city.jpeg") }
      let(:image_src) { "#{image_blob.to_global_id}#{suffix}" }

      it "does not pick the blob" do
        expect(description_blob).to be_nil
      end
    end
  end

  context "when the GlobalID of a blob that is not an editor image has a percent-encoded ID" do
    let(:image_blob) { create_file_blob(filename: "city.jpeg") }
    let(:image_src) { "gid://decidim-app/ActiveStorage::Blob/#{image_blob.id.to_s.chars.map { |c| format("%%%02X", c.ord) }.join}" }

    it "does not pick the blob" do
      expect(description_blob).to be_nil
    end
  end

  context "when the image is the GlobalID of a blob with a variation key" do
    let(:image_blob) { create(:editor_image, organization:).file.blob }
    let(:image_src) { "#{image_blob.to_global_id}/#{Base64.strict_encode64({ resize_to_limit: [100, 100] }.to_json)}" }

    it "picks the blob" do
      expect(resolved_blob).to eq(image_blob)
    end
  end
end
