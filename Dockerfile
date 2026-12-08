# ---- build stage: compile native deps (zlib-sync, bufferutil, utf-8-validate) ----
FROM node:24-bookworm-slim AS deps
WORKDIR /app
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 make g++ \
 && rm -rf /var/lib/apt/lists/*
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# ---- runtime stage ----
FROM node:24-bookworm-slim
ENV NODE_ENV=production
WORKDIR /app

COPY --from=deps --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node . .

# json/auto holds runtime state (bot status + version); it's mounted as a volume
RUN mkdir -p json/auto && chown node:node json/auto

USER node
EXPOSE 6880
CMD ["node", "capella.js"]
