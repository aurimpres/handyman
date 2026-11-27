FROM ruby:3.3-slim-bookworm

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
      build-essential \
      libpq-dev \
      git \
      curl \
      imagemagick \
      libvips42 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /rails

COPY Gemfile Gemfile.lock ./
RUN bundle lock --remove-platform aarch64-linux aarch64-linux-gnu aarch64-linux-musl \
      arm-linux-gnu arm-linux-musl arm64-darwin x86_64-darwin x86_64-linux-musl \
    2>/dev/null; bundle install

# Download tailwindcss binary (tailwindcss-ruby ships the pure-ruby gem without native binary)
RUN mkdir -p /usr/local/lib/tailwindcss && \
    curl -fsSL "https://github.com/tailwindlabs/tailwindcss/releases/download/v4.3.4/tailwindcss-linux-x64" \
    -o /usr/local/lib/tailwindcss/tailwindcss && \
    chmod +x /usr/local/lib/tailwindcss/tailwindcss

COPY . .

RUN chmod +x bin/* && cp bin/docker-entrypoint /usr/local/bin/docker-entrypoint

# Compile assets for production (Tailwind + Propshaft fingerprinting)
RUN TAILWINDCSS_INSTALL_DIR=/usr/local/lib/tailwindcss \
    SECRET_KEY_BASE=dummy \
    RAILS_ENV=production \
    bundle exec rails tailwindcss:build assets:precompile

EXPOSE 3000

ENTRYPOINT ["docker-entrypoint"]
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
