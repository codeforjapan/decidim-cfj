# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Missing packs" do
  let(:organization) { create(:organization) }

  context "when the file does not exist" do
    it "returns 404 that is not cached" do
      host! organization.host
      get "/decidim-packs/js/decidim_core-0000.js"

      expect(response).to have_http_status(:not_found)
      expect(response.headers["Cache-Control"]).to eq("no-store")
    end

    it "returns the same 404 when the organization is unknown" do
      host! "unknown.example.org"
      get "/decidim-packs/js/decidim_core-0000.js"

      expect(response).to have_http_status(:not_found)
      expect(response.headers["Cache-Control"]).to eq("no-store")
      expect(response.headers["Location"]).to be_nil
    end
  end

  context "when the file exists" do
    let(:path) { Rails.public_path.join("decidim-packs/zz-packs-not-found-spec.js") }

    before do
      FileUtils.mkdir_p(path.dirname)
      File.write(path, "ok")
    end

    after { FileUtils.rm_f(path) }

    it "serves the file" do
      host! organization.host
      get "/decidim-packs/zz-packs-not-found-spec.js"

      expect(response).to have_http_status(:ok)
      expect(response.body).to eq("ok")
    end
  end

  it "leaves other paths to the application" do
    host! organization.host
    get "/decidim-packsx/js/decidim_core-0000.js"

    expect(response.headers["Cache-Control"]).not_to eq("no-store")
  end

  it "comes right after the static file server" do
    middlewares = Rails.application.middleware.map(&:klass)

    expect(middlewares.index(DecidimCfjPacksNotFound::Middleware)).to eq(middlewares.index(Decidim::Middleware::StaticDispatcher) + 1)
  end
end
