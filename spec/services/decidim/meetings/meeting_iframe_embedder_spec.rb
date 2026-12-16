# frozen_string_literal: true

require "rails_helper"

# 本家 decidim/decidim#18199（0.32-stable #18301）の spec のうち、写した部分の分。
RSpec.describe Decidim::Meetings::MeetingIframeEmbedder do
  subject { described_class.new(url) }

  let(:request_host) { "decidim.org" }
  let(:youtube_video_id) { "aiyHi9MzW30" }
  let(:transformed_youtube_url) { "https://www.youtube-nocookie.com/embed/#{youtube_video_id}" }
  let(:html_payload) { "abc%22%3E%20--%3E%3Cimg%20src%3Dx%20onerror%3Dalert(1)%3E" }

  before do
    allow(Decidim::Meetings).to receive(:embeddable_services).and_return(%w(www.youtube.com www.twitch.tv meet.jit.si))
  end

  describe "#embed_transformed_url" do
    context "with a youtube watch URL" do
      let(:url) { "https://www.youtube.com/watch?v=#{youtube_video_id}&start=30" }

      it "is transformed without the original query string" do
        expect(subject.embed_transformed_url(request_host)).to eq(transformed_youtube_url)
      end
    end

    %w(embed live shorts).each do |youtube_path|
      context "with a youtube #{youtube_path} URL" do
        let(:url) { "https://www.youtube.com/#{youtube_path}/#{youtube_video_id}" }

        it "is transformed" do
          expect(subject.embed_transformed_url(request_host)).to eq(transformed_youtube_url)
        end
      end

      context "with an HTML payload percent-encoded in the #{youtube_path} path" do
        let(:url) { "https://www.youtube.com/#{youtube_path}/#{html_payload}" }

        it "is not transformed" do
          expect(subject.embed_transformed_url(request_host)).to eq(url)
        end
      end
    end

    context "with a youtube embed URL with a query string" do
      let(:url) { "https://www.youtube.com/embed/#{youtube_video_id}?start=30" }

      it "is transformed preserving the original query string" do
        expect(subject.embed_transformed_url(request_host)).to eq("#{transformed_youtube_url}?start=30")
      end
    end

    context "with an HTML payload percent-encoded in the v parameter" do
      let(:url) { "https://www.youtube.com/watch?v=#{html_payload}" }

      it "is not transformed" do
        expect(subject.embed_transformed_url(request_host)).to eq(url)
      end
    end

    context "with an unknown youtube path" do
      let(:url) { "https://www.youtube.com/channel/#{youtube_video_id}" }

      it "is not transformed" do
        expect(subject.embed_transformed_url(request_host)).to eq(url)
      end
    end
  end

  describe "#embed_code" do
    context "with a YouTube URL" do
      let(:url) { "https://www.youtube.com/watch?v=#{youtube_video_id}" }

      it "includes the embed url" do
        expect(subject.embed_code(request_host)).to include(%(src="#{transformed_youtube_url}"))
      end
    end

    context "with an HTML payload percent-encoded in the v parameter" do
      let(:url) { "https://www.youtube.com/watch?v=#{html_payload}" }

      it "does not include the decoded payload" do
        embed_code = subject.embed_code(request_host)

        expect(embed_code).not_to include("<img src=x onerror=alert(1)>")
        expect(embed_code).not_to include(%(embed/abc">))
      end
    end

    context "with a meet.jit.si URL containing a comment terminator" do
      let(:url) { "https://meet.jit.si/decidim-meeting?x=-->" }

      it "escapes the url in the src attribute" do
        embed_code = subject.embed_code(request_host)

        expect(embed_code).not_to include("?x=-->")
        expect(embed_code).to include("?x=--&gt;")
      end
    end

    context "with a Twitch URL" do
      let(:url) { "https://www.twitch.tv/videos/920134652" }

      it "escapes the ampersand in the query string" do
        expect(subject.embed_code(request_host)).to include(%(src="https://player.twitch.tv/?video=920134652&amp;parent=#{request_host}"))
      end
    end
  end
end
