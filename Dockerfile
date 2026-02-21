FROM ruby:3.3.0-alpine

WORKDIR /app

# Install dependencies
RUN apk add --no-cache \
  build-base \
  sqlite-dev \
  tzdata \
  postgresql-client \
  nodejs \
  npm

# Copy Gemfile
COPY Gemfile Gemfile.lock ./

# Install gems
RUN bundle install --without development test

# Copy application code
COPY . .

# Precompile assets
RUN RAILS_ENV=production bundle exec rails assets:precompile --trace 2>/dev/null || true

# Create non-root user
RUN addgroup -g 1000 app && \
    adduser -D -u 1000 -G app app && \
    chown -R app:app /app

USER app

# Expose port
EXPOSE 3000

# Start application
CMD ["rails", "server", "-b", "0.0.0.0"]
