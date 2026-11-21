FROM node:24-alpine

WORKDIR /app

COPY proxy.mjs ./

ENV NODE_ENV=production
ENV PORT=8081

USER node

EXPOSE 8081

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8081/healthz || exit 1

CMD ["node", "proxy.mjs"]
