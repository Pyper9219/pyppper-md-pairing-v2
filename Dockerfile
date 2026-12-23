# Use Node 20 for better-sqlite3 compatibility
ARG CACHEBUST=7
FROM node:20.18.0-alpine AS builder

WORKDIR /app

# Use cache bust arg in COPY to invalidate cache
COPY package.json package.json.${CACHEBUST}

# Rename back to package.json for npm install
RUN mv package.json.${CACHEBUST} package.json

# Use cache bust arg
RUN echo "Cache bust: ${CACHEBUST}"

# Install only pairing dependencies
RUN npm install --omit=dev --legacy-peer-deps

# Production stage
FROM node:20.18.0-alpine

WORKDIR /app

# Use cache bust arg
RUN echo "Cache bust: ${CACHEBUST}"

# Copy built dependencies
COPY --from=builder /app/node_modules ./node_modules

# Copy pairing server files
COPY server.js ./
COPY public ./public

EXPOSE 5000

CMD ["node", "server.js"]
