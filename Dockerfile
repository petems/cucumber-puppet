# syntax=docker/dockerfile:1
FROM ruby:2.3

WORKDIR /app

# Copy gemspec and Gemfile first for layer caching
COPY Gemfile Gemfile
COPY cucumber-puppet.gemspec cucumber-puppet.gemspec

# Gemspec uses git ls-files, so init a dummy repo for bundle install
RUN git init && \
    git config user.email "test@test.com" && \
    git config user.name "test" && \
    git add -A && \
    git commit -m "init" --allow-empty

# Cache bundle install - only re-runs when gemspec/Gemfile change
RUN --mount=type=cache,target=/usr/local/bundle/cache \
    bundle install

# Now copy the full source
COPY . .

CMD ["bundle", "exec", "rake", "tests"]
