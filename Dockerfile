# Image de production : build Angular, puis fichiers statiques servis par nginx (port 8080, non root).
# La configuration d'exécution (assets/app-config.json) est remplacée au déploiement (ConfigMap),
# donc la même image sert pour tous les environnements.
FROM node:__NODE_VERSION__-alpine AS build
WORKDIR /app
ENV HUSKY=0
RUN if [ "__PKG_MGR__" != "npm" ]; then npm install -g __PKG_MGR__; fi
COPY package.json package-lock.json* pnpm-lock.yaml* yarn.lock* ./
RUN __PKG_MGR__ install
COPY . .
RUN __PKG_MGR_RUN__ build

FROM nginxinc/nginx-unprivileged:stable-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/*/browser /usr/share/nginx/html
EXPOSE 8080
