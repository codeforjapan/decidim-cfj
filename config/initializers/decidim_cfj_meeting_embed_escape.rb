# frozen_string_literal: true

require "cgi"

# Backport of the security part of decidim/decidim#18199 (0.32-stable #18301).
# Remove this file when upgrading to a Decidim version that includes it.
#
# The YouTube video id is decoded from the online meeting URL and was put into
# the embed code and the CSP header as is. The video id is now validated, the
# iframe src is escaped and the meeting URL is no longer added to frame-src.
module DecidimCfjMeetingIframeEmbedderEscape
  YOUTUBE_EMBED_PATH = %r{\A/(?:embed|live|shorts)/([^/]+)\z}
  YOUTUBE_VIDEO_ID_REGEXP = /\A[A-Za-z0-9_-]+\z/

  def embed_code(request_host)
    return nil if parsed_online_meeting_uri.nil?

    <<~HTML
      <div class="disabled-iframe">
        <!-- <iframe
          allow="camera; microphone; fullscreen; display-capture; autoplay"
          loading="lazy"
          src="#{CGI.escapeHTML(embed_transformed_url(request_host).to_s)}"
          style="height: 100%; width: 100%; border: 0px;"></iframe> -->
      </div>
    HTML
  end

  private

  def transform_youtube_url(uri)
    video_id, query = youtube_video_id_and_query(uri)

    return online_meeting_service_url if video_id.blank? || !video_id.match?(YOUTUBE_VIDEO_ID_REGEXP)

    "https://www.youtube-nocookie.com/embed/#{video_id}#{query}"
  end

  def youtube_video_id_and_query(uri)
    video_id = uri.path.to_s[YOUTUBE_EMBED_PATH, 1]

    if video_id.present?
      query = uri.query.present? ? "?#{uri.query}" : ""
      return [video_id, query]
    end

    [CGI.parse(uri.query.to_s)["v"]&.first, ""]
  end
end

module DecidimCfjMeetingsNoFrameSrcAppend
  private

  def add_additional_csp_directives; end
end

Rails.application.config.to_prepare do
  Decidim::Meetings::MeetingIframeEmbedder.prepend(DecidimCfjMeetingIframeEmbedderEscape)
  Decidim::Meetings::ApplicationController.prepend(DecidimCfjMeetingsNoFrameSrcAppend)
end
