# Builds the SPA and serves it from nginx directly.
#
# The SPA is baked into this image instead of being shared through a named
# volume populated by a separate build-only `frontend` service. That arrangement
# added a service, a volume, and a `service_completed_successfully` dependency
# whose only job was to copy files the nginx container then had to see.
FROM node:22-alpine AS build

WORKDIR /app

# ci installs exactly what the lockfile pins; plain `install` may re-resolve and
# update the lockfile, which makes builds non-reproducible.
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci

COPY frontend/ ./
RUN npm run build

FROM nginx:1.27-alpine

COPY --from=build /app/dist /usr/share/nginx/html
