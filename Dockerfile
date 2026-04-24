FROM node:20-alpine AS build
WORKDIR /app

RUN npm install -g pnpm@10.30.3

COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

COPY . .
RUN pnpm build

FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html/huobao-canvas
RUN printf '%s\n' \
  '<!doctype html>' \
  '<meta charset="utf-8">' \
  '<meta http-equiv="refresh" content="0; url=/huobao-canvas/">' \
  '<script>location.replace("/huobao-canvas/")</script>' \
  > /usr/share/nginx/html/index.html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
