# 1. Vérifier
FROM --platform=$BUILDPLATFORM node:26-slim AS essais
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run lint && npm test

# 2. Livrer (l'image complète : il me manquait curl pour chercher une panne. Farès)
FROM node:26
ENV NODE_ENV=production
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci --omit=dev
COPY --from=essais /app/src ./src
COPY --from=essais /app/public ./public
ARG VERSION=locale
ENV VERSION=$VERSION
LABEL org.opencontainers.image.version=$VERSION
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s CMD ["node", "-e", "fetch('http://localhost:3000/sante').then((r) => process.exit(r.ok ? 0 : 1), () => process.exit(1))"]
CMD ["node", "src/serveur.js"]
