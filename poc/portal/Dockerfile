# syntax=docker/dockerfile:1
# Multi-stage build of the portal (build inside the image so CI needs only Docker).

FROM node:24-trixie-slim AS build
# Build tools only exist in the build stage; the runtime base image is rebuilt and rescanned on every release.
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends python3 g++ make && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY .yarn ./.yarn
COPY .yarnrc.yml backstage.json package.json yarn.lock tsconfig.json ./
COPY packages ./packages
COPY plugins ./plugins
RUN yarn install --immutable
RUN yarn tsc && yarn --cwd packages/backend build

FROM node:24-trixie-slim
# tini only; versions follow the patched base image (Trivy scans the final image before push).
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends tini && rm -rf /var/lib/apt/lists/*
ENV NODE_ENV=production NODE_OPTIONS=--no-node-snapshot
WORKDIR /app
COPY --chown=node:node .yarn ./.yarn
COPY --chown=node:node .yarnrc.yml backstage.json ./
COPY --from=build --chown=node:node /app/yarn.lock /app/package.json /app/packages/backend/dist/skeleton.tar.gz ./
RUN tar xzf skeleton.tar.gz && rm skeleton.tar.gz && \
    yarn workspaces focus --all --production && rm -rf "$(yarn cache clean)"
COPY --from=build --chown=node:node /app/packages/backend/dist/bundle.tar.gz ./
COPY --chown=node:node app-config.yaml app-config.production.yaml ./
RUN tar xzf bundle.tar.gz && rm bundle.tar.gz
USER node
EXPOSE 7007
ENTRYPOINT ["tini", "--"]
CMD ["node", "packages/backend", "--config", "app-config.yaml", "--config", "app-config.production.yaml"]
