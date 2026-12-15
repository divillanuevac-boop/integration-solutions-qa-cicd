FROM node:26-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
COPY --chown=node:node . .
RUN chown node:node /app
USER node
CMD ["node", "node_modules/jest/bin/jest.js"]
