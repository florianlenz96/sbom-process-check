ARG BASE_IMAGE=node:16-alpine3.16
FROM ${BASE_IMAGE}

WORKDIR /app

COPY demo-app/package.json ./

ARG SANITIZE_VERSION=1.4.2
RUN npm install --omit=dev --no-audit --no-fund \
  && npm install --omit=dev --no-audit --no-fund "sanitize-html@${SANITIZE_VERSION}"

COPY demo-app/server.js ./

EXPOSE 3000

CMD ["npm", "start"]
