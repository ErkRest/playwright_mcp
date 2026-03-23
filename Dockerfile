# Dockerfile for Playwright MCP Server
# Uses debian slim + node, installs Playwright dependencies and Chromium
# This is intended to be portable; for official Playwright images (faster), swap base image when suitable for your platform.

FROM node:20-bullseye-slim

# metadata
LABEL org.opencontainers.image.source="playwright_mcp"

# Store Playwright browsers in a fixed path accessible to all users
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

# Install packages required by Playwright and for building native modules
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
     ca-certificates \
     fonts-liberation \
     libnss3 \
     libatk1.0-0 \
     libatk-bridge2.0-0 \
     libcups2 \
     libxcomposite1 \
     libxdamage1 \
     libxrandr2 \
     libxkbcommon0 \
     libgbm1 \
     libasound2 \
     libpangocairo-1.0-0 \
     libgtk-3-0 \
     wget \
     ca-certificates \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src/app

# copy package metadata first for better docker caching
COPY package.json package-lock.json ./

# install all dependencies (including devDependencies needed for the build)
RUN npm ci

# copy app source
COPY . ./

# compile TypeScript to dist/
RUN npm run build

# remove dev dependencies after build
RUN npm prune --production

# install playwright browsers (chromium) into the shared path — required at runtime
RUN npx playwright install --with-deps chromium || npx playwright install chromium

# ensure screenshots dir exists and browser path is accessible to the node user
RUN mkdir -p /usr/src/app/screenshots \
  && chown -R node:node /usr/src/app/screenshots \
  && chmod -R 755 /ms-playwright

# use non-root user where possible
USER node

ENV PORT=3000
EXPOSE ${PORT}

# default command (production): build then start (assumes project already built)
CMD ["bash","-lc","npm run start"]
