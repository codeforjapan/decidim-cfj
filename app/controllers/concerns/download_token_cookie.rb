# frozen_string_literal: true

# Tells the page that submitted a form that the file download it asked for has started.
#
# When the response is a download the browser stays on the form page, so the page cannot tell
# by itself when the request is over and its submit button can be enabled again. The form posts
# a random token, and the download response sets a cookie named after it that the page
# polls for (see app/packs/src/decidim/cfj/download_form.js). Naming the cookie after the token
# keeps submissions from other tabs from overwriting each other's notice.
module DownloadTokenCookie
  extend ActiveSupport::Concern

  COOKIE_PREFIX = "download_token"
  TOKEN_FORMAT = /\A[A-Za-z0-9-]{1,64}\z/
  # Browsers throttle timers in background tabs (Chrome down to once a minute), so the cookie has
  # to outlive a long pause in polling. The page deletes it as soon as it sees it; only a tab closed
  # before that leaves one behind until it expires.
  COOKIE_LIFETIME = 1.hour

  private

  # Call right before send_data.
  def set_download_token_cookie
    token = params[:download_token].to_s
    return unless token.match?(TOKEN_FORMAT)

    cookies["#{COOKIE_PREFIX}_#{token}"] = { value: "1", expires: COOKIE_LIFETIME.from_now, httponly: false, same_site: :lax }
  end
end
