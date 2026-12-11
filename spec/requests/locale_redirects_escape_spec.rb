# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Redirect to the path with the locale" do
  let(:organization) { create(:organization, available_locales: [:ja, :en], default_locale: :ja) }

  before { host! organization.host }

  {
    "/meetings/foo" => "/meetings/foo",
    "/processes/slug/f/1/proposals" => "/processes/slug/f/1/proposals",
    "/meetings/$%7Blink%7D" => "/meetings/%24%7Blink%7D",
    "/processes/a%20b" => "/processes/a%20b",
    "/meetings/a%22b" => "/meetings/a%22b",
    "/meetings/a%25b" => "/meetings/a%25b",
    "/meetings/a%3Fb" => "/meetings/a%3Fb",
    "/profiles/#{ERB::Util.url_encode("日本語")}" => "/profiles/#{ERB::Util.url_encode("日本語")}",
    "/admin/a%7Bb" => "/admin/a%7Bb"
  }.each do |path, destination|
    it "redirects #{path} to #{destination} with the locale" do
      get path

      expect(response).to have_http_status(:moved_permanently)
      expect(URI(response.location).path).to match(%r{\A/(ja|en)#{Regexp.escape(destination)}\z})
    end
  end

  it "keeps the query string" do
    get "/meetings/foo?filter%5Bwith_any_date%5D=past"

    expect(URI(response.location).request_uri).to match(%r{\A/(ja|en)/meetings/foo\?filter%5Bwith_any_date%5D=past\z})
  end
end
