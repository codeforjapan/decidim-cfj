# frozen_string_literal: true

require "rails_helper"

# Covers config/initializers/open_data_controller_override.rb (#881).
RSpec.describe "Open data download" do
  let(:organization) { create(:organization) }
  let(:filename) { organization.open_data_file_path }
  let(:download_path) { "/#{organization.default_locale}/open-data/download" }

  def attach_export(content, created_at:)
    organization.open_data_files.attach(io: StringIO.new(content), filename:, content_type: "application/zip")
    organization.open_data_files_attachments.order(:id).last.update!(created_at:)
  end

  def exports
    organization.reload.open_data_files.select { |file| file.blob.filename.to_s == filename }
  end

  before do
    host! organization.host
    organization.open_data_files.purge
  end

  context "when several exports share the filename" do
    before do
      attach_export("export of three days ago", created_at: 3.days.ago)
      attach_export("export of two days ago", created_at: 2.days.ago)
      attach_export("export of yesterday", created_at: 1.day.ago)
    end

    it "serves the most recent one" do
      get download_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to eq("export of yesterday")
    end

    it "serves the most recent one even when it was not attached last" do
      organization.open_data_files_attachments.order(:id).first.update!(created_at: 1.hour.ago)

      get download_path

      expect(response.body).to eq("export of three days ago")
    end

    it "serves the new export and drops the old ones once the job has run" do
      Decidim::OpenDataJob.perform_now(organization)

      expect(exports.size).to eq(1)

      get download_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to eq(exports.first.blob.download)
      expect(response.body).to start_with("PK")
    end
  end

  context "when there is no export yet" do
    it "schedules the generation" do
      expect { get download_path }.to have_enqueued_job(Decidim::OpenDataJob).with(organization, nil)

      expect(response).to have_http_status(:found)
    end
  end
end
