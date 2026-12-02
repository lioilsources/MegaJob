# Coordinator console (SvelteKit, adapter-node). Build context: repo root.
FROM node:22-slim AS build
WORKDIR /src
COPY package.json package-lock.json ./
COPY packages/contracts/package.json packages/contracts/
COPY apps/console/package.json apps/console/
RUN npm ci --ignore-scripts
COPY packages/contracts packages/contracts
COPY apps/console apps/console
RUN npm run i18n -w console && npm run build -w console && npm prune --omit=dev

FROM node:22-slim
WORKDIR /app
ENV NODE_ENV=production PORT=3000
COPY --from=build /src/node_modules node_modules
COPY --from=build /src/apps/console/build build
COPY --from=build /src/apps/console/package.json .
USER node
EXPOSE 3000
CMD ["node", "build"]
