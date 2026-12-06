# Stage 1: bina static site dengan Vite. Preflight (npm test) jalan dulu,
# jadi kalau ship.config.json rosak, build gagal di sini — bukan di web server.
FROM node:22-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm test && npm run build

# Stage 2: serve hasil build dengan Nginx. Imej akhir kecil sebab node_modules
# dan source tidak dibawa masuk.
FROM nginx:stable-alpine

COPY --from=build /app/dist/ /usr/share/nginx/html/

EXPOSE 80
