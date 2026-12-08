# Étape 1 : Construction du frontend (Vite)
FROM node:20-slim AS builder
WORKDIR /app
ENV NODE_OPTIONS="--max-old-space-size=512"
COPY package*.json ./
RUN npm install --no-audit --no-fund --maxsockets=3 --fetch-retries=5
COPY . .
RUN npm run build

# Étape 2 : Image d'exécution de production
FROM node:20-slim

# Outils natifs nécessaires pour la compilation de better-sqlite3
RUN apt-get update && apt-get install -y python3 make g++ && rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV NODE_OPTIONS="--max-old-space-size=512"

# Installation exclusive des dépendances de production
COPY package*.json ./
RUN npm install --omit=dev --no-audit --no-fund --maxsockets=3 --fetch-retries=5

# Copie du serveur et du bundle frontend généré à l'étape 1
COPY server.ts ./
COPY tsconfig.json ./
COPY --from=builder /app/dist ./dist

# Création des dossiers de données et de plannings
RUN mkdir -p /app/data /app/plannings

ENV NODE_ENV=production
ENV DB_PATH=/app/data/guards.db
ENV PORT=3000

EXPOSE 3000

CMD ["npx", "tsx", "server.ts"]
