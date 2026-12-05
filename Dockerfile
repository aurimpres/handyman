# Multi-stage build. `runtime` (last stage) is the slim production image CI
# builds and publishes. The dev compose targets `dev`, which keeps the build
# toolchain and the development/test gems for the in-container test workflow.

ARG RUBY_VERSION=3.3

# ── Base: shared runtime foundation (production defaults + runtime libs only) ──
FROM ruby:${RUBY_VERSION}-slim-bookworm AS base
WORKDIR /rails
ENV RAILS_ENV=production \
    BUNDLE_PATH=/usr/local/bundle \
    TAILWINDCSS_INSTALL_DIR=/usr/local/lib/tailwindcss
# libpq5 = Postgres client lib (pg); imagemagick = Active Storage variants (mini_magick)
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends libpq5 imagemagick && \
    rm -rf /var/lib/apt/lists/*

# ── Build: compile gems + precompile assets (needs the toolchain) ──
FROM base AS build
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends build-essential libpq-dev git curl && \
    rm -rf /var/lib/apt/lists/*

COPY Gemfile Gemfile.lock ./
RUN bundle lock --remove-platform aarch64-linux aarch64-linux-gnu aarch64-linux-musl \
      arm-linux-gnu arm-linux-musl arm64-darwin x86_64-darwin x86_64-linux-musl 2>/dev/null; \
    bundle config set --local without "development test" && \
    bundle install --jobs 4 && \
    rm -rf "${BUNDLE_PATH}"/cache "${BUNDLE_PATH}"/ruby/*/cache

# tailwindcss standalone binary (tailwindcss-ruby ships no native binary)
RUN mkdir -p "${TAILWINDCSS_INSTALL_DIR}" && \
    curl -fsSL "https://github.com/tailwindlabs/tailwindcss/releases/download/v4.3.4/tailwindcss-linux-x64" \
      -o "${TAILWINDCSS_INSTALL_DIR}/tailwindcss" && \
    chmod +x "${TAILWINDCSS_INSTALL_DIR}/tailwindcss"

COPY . .

# Compile assets for production (Tailwind + Propshaft fingerprinting)
RUN SECRET_KEY_BASE=dummy bundle exec rails tailwindcss:build assets:precompile

# ── Dev: adds the development/test gems (targeted by the dev compose) ──
FROM build AS dev
RUN bundle config unset --local without && \
    bundle install --jobs 4
CMD ["bin/rails", "server", "-b", "0.0.0.0"]

# ── Runtime: slim production image, LAST stage so `docker build` defaults to it.
# No build toolchain, no dev/test gems. CI publishes this. ──
FROM base AS runtime
COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --from=build "${TAILWINDCSS_INSTALL_DIR}" "${TAILWINDCSS_INSTALL_DIR}"
COPY --from=build /rails /rails

RUN chmod +x bin/* && cp bin/docker-entrypoint /usr/local/bin/docker-entrypoint

EXPOSE 3000
ENTRYPOINT ["docker-entrypoint"]
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
