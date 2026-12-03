# frozen_string_literal: true

# 静的ファイルの配信で見つからなかった packs は、Decidim に渡さずにその場で 404 を返す。
# Decidim のエラー画面は、組織が見つからないと /system へリダイレクトし、それを CloudFront がキャッシュしてしまう。
module DecidimCfjPacksNotFound
  PATH_PREFIX = "/decidim-packs/"

  class Middleware
    def initialize(app)
      @app = app
    end

    def call(env)
      return @app.call(env) unless env["PATH_INFO"].to_s.start_with?(PATH_PREFIX)

      [404, { "content-type" => "text/plain", "cache-control" => "no-store" }, ["Not Found"]]
    end
  end
end

Rails.application.config.middleware.insert_after ActionDispatch::Static, DecidimCfjPacksNotFound::Middleware if Rails.application.config.public_file_server.enabled
