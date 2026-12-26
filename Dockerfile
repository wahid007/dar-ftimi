# 1. Vérifier
FROM --platform=$BUILDPLATFORM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS essais
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run lint && npm test

# 2. Préparer les bibliothèques
FROM --platform=$BUILDPLATFORM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS bibliotheques
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci --omit=dev

# 3. Livrer : Node et le site. Ni npm, ni terminal
FROM gcr.io/distroless/nodejs26-debian13:nonroot@sha256:1999add58ac3e8267655ac284abb7a518edd4bc39c2d41fa77beb50844421661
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
