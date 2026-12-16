# frozen_string_literal: true

require "rails_helper"
require "decidim/meetings/test/factories"

# 本家 decidim/decidim#18199（0.32-stable #18301）の写し。
RSpec.describe "YouTube online meeting URL embedding" do
  let(:organization) { create(:organization, available_locales: [:en], default_locale: :en) }
  let(:participatory_space) { create(:participatory_process, :published, organization:) }
  let(:component) { create(:meeting_component, :published, participatory_space:) }
  let(:author) { create(:user, :confirmed, organization:) }
  let(:online_meeting_url) { "https://www.youtube.com/watch?v=pj_2G3x6-Zk" }

  let!(:meeting) do
    create(
      :meeting,
      :published,
      :online,
      :live,
      :embed_in_meeting_page_iframe_embed_type,
      component:,
      author:,
      online_meeting_url:,
      iframe_access_level: :all
    )
  end

  let(:meeting_path) { Decidim::EngineRouter.main_proxy(component).meeting_path(meeting) }
  let(:live_event_path) { Decidim::EngineRouter.main_proxy(component).meeting_live_event_path(meeting_id: meeting.id) }
  let(:frame_src) { response.headers["Content-Security-Policy"][/frame-src [^;]+/] }

  before { host! organization.host }

  describe "control" do
    it "embeds the youtube-nocookie player on the live event page" do
      get live_event_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("https://www.youtube-nocookie.com/embed/pj_2G3x6-Zk")
    end

    it "does not add the meeting URL to the frame-src directive" do
      get meeting_path

      expect(response).to have_http_status(:ok)
      expect(frame_src).not_to include("youtube-nocookie.com/embed")
    end
  end

  describe "security" do
    context "with an HTML payload percent-encoded in the v parameter" do
      let(:online_meeting_url) { "https://www.youtube.com/watch?v=abc%22%3E%20--%3E%3Cimg%20src%3Dx%20onerror%3Dalert(1)%3E" }

      it "does not render the decoded markup on the live event page" do
        get live_event_path

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("<img src=x onerror=alert(1)>")
      end

      it "does not render the decoded markup on the meeting page" do
        get meeting_path

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("<img src=x onerror=alert(1)>")
      end
    end

    context "with a CSP directive percent-encoded in the v parameter" do
      let(:online_meeting_url) { "https://www.youtube.com/watch?v=abc%3B%20script-src%20%27unsafe-inline%27" }

      it "does not inject a new directive into the Content-Security-Policy header" do
        get meeting_path

        expect(response).to have_http_status(:ok)
        expect(response.headers["Content-Security-Policy"]).not_to include("embed/abc; script-src 'unsafe-inline'")
      end
    end
  end
end
