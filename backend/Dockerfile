FROM node:22-slim AS builder

WORKDIR /app

COPY ./package*.json ./

RUN npm ci --omit=dev

FROM node:22-slim

WORKDIR /app

COPY --from=builder --chown=node:node /app/node_modules ./node_modules

COPY --chown=node:node package*.json ./
COPY --chown=node:node src/ ./src/

USER node

EXPOSE 3000

CMD ["node", "src/server.js"]