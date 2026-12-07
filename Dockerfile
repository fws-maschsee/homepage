FROM node:26-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS builder

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci

COPY . .

RUN npm run build

FROM node:26-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS runner

WORKDIR /app

ENV NODE_ENV=production
# `::` bindet dual-stack (IPv4 und IPv6).
ENV HOST=::
ENV PORT=3000

COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json /app/package-lock.json ./

# `npm ci`, nicht `npm install`: sonst andere Versionen als die, gegen die dist/ gebaut wurde.
RUN npm ci --omit=dev

EXPOSE 3000

CMD ["node", "./dist/server/entry.mjs", "--host", "0.0.0.0", "--port", "3000"]
