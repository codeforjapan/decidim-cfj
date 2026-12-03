# frozen_string_literal: true

require "rails_helper"

# CacheStore does not apply config.action_dispatch.cookies_same_site_protection
# to the session cookie, so the environment files set SameSite themselves.
describe "session store SameSite configuration" do
  let(:app) do
    lambda do |env|
      env["rack.session"][:foo] = "bar"
      [200, {}, []]
    end
  end
  let(:session_store) do
    ActionDispatch::Session::CacheStore.new(
      app,
      cache: ActiveSupport::Cache::MemoryStore.new,
      key: "decidim_session",
      expire_after: Decidim.config.expire_session_after,
      same_site: :lax
    )
  end
  let(:env) { Rack::MockRequest.env_for("https://example.org/").merge(Rails.application.env_config) }
  let(:set_cookie) do
    _status, headers, _body = ActionDispatch::Cookies.new(session_store).call(env)
    Array(headers["set-cookie"]).join("\n")
  end

  it "sends the session cookie with SameSite=Lax" do
    expect(set_cookie).to match(/^decidim_session=.*; samesite=lax/i)
  end

  it "sets SameSite=Lax on the session cookie in the environment files" do
    %w(production development).each do |env|
      line = Rails.root.join("config/environments/#{env}.rb").readlines
                  .find { |l| l.include?("config.session_store(") }

      expect(line).to include("same_site: :lax"), "#{env}.rb does not set same_site: :lax"
    end
  end
end
