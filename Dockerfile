# 1. Vérifier
FROM --platform=$BUILDPLATFORM node:26-slim AS essais
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run lint && npm test

# 2. Préparer les bibliothèques
FROM --platform=$BUILDPLATFORM node:26-slim AS bibliotheques
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci --omit=dev

# 3. Livrer : Node et le site. Ni npm, ni terminal
FROM gcr.io/distroless/nodejs26-debian13:nonroot
ENV NODE_ENV=production
WORKDIR /app
COPY package.json ./
COPY --from=bibliotheques /app/node_modules ./node_modules
COPY --from=essais /app/src ./src
COPY --from=essais /app/public ./public
ARG VERSION=locale
ENV VERSION=$VERSION
LABEL org.opencontainers.image.version=$VERSION
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s CMD ["/nodejs/bin/node", "-e", "fetch('http://localhost:3000/sante').then((r) => process.exit(r.ok ? 0 : 1), () => process.exit(1))"]
CMD ["src/serveur.js"]
