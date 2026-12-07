FROM node:22.23.4-trixie-slim AS node

FROM ruby:3.4.13-slim-trixie

# Debian のセキュリティ更新を入れるときは、この値を変えて apt の層を作り直す。
# 変えないと、GitHub Actions のビルドのキャッシュで古いパッケージが使い回される。
ARG APT_REFRESH=2026-12-07

# for build-dep
RUN  echo "apt refresh: ${APT_REFRESH}" && \
     apt-get update && \
     apt-get install -y --no-install-recommends \
        build-essential \
        libpq-dev \
        postgresql-client \
        libicu-dev \
        zlib1g-dev \
        imagemagick \
        libvips42t64 \
        git \
        curl \
        p7zip \
        chromium-driver \
        fonts-ipaexfont-gothic \
        wget && \
    apt-get clean && \
    apt-get autoremove && \
    rm -rf /var/lib/apt/lists/*

# node install
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --from=node /opt/yarn-* /opt/yarn
RUN ln -s /opt/yarn/bin/yarn /usr/local/bin/yarn \
  && ln -s /opt/yarn/bin/yarn /usr/local/bin/yarnpkg \
  && ln -s /usr/local/bin/node /usr/local/bin/nodejs \
  && ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm

ARG RAILS_ENV="production"

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    BUNDLER_JOBS=4 \
    BUNDLER_VERSION=2.6.9 \
    APP_HOME=/app \
    RAILS_ENV=${RAILS_ENV} \
    RAILS_LOG_TO_STDOUT=true \
    RAILS_SERVE_STATIC_FILES=true \
    SECRET_KEY_BASE=placeholder \
    SLACK_API_TOKEN=xoxbdummy

WORKDIR $APP_HOME

COPY Gemfile Gemfile.lock ./

COPY omniauth-line_login /app/omniauth-line_login
COPY decidim-user_extension /app/decidim-user_extension

# bundle install
RUN gem install bundler:${BUNDLER_VERSION} \
    && bundle config --global jobs ${BUNDLER_JOBS} \
    && if [ "${RAILS_ENV}" = "production" ];then \
            bundle install --without development test \
        ;else \
            bundle install \
        ;fi

COPY . $APP_HOME

RUN cp ./entrypoint /usr/bin/entrypoint \
    && chmod +x /usr/bin/entrypoint \
    && chmod -R +x ./bin/

RUN yarn install \
    && SKIP_REDIS_SETUP=true ./bin/rails assets:precompile \
    && yarn cache clean

ENTRYPOINT ["entrypoint"]

EXPOSE 3000

CMD ["./bin/rails", "s", "-b", "0.0.0.0"]
