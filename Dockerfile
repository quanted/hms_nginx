ARG DJANGO_IMAGE

FROM ${DJANGO_IMAGE} AS django-static

FROM nginx:stable-alpine3.19-slim

RUN rm /etc/nginx/conf.d/default.conf

COPY nginx.conf /etc/nginx/conf.d

RUN apk update && \
	apk upgrade --available
RUN apk upgrade busybox --repository=http://dl-cdn.alpinelinux.org/alpine/edge/main

ARG APP_USER=nginx

RUN mkdir /src

# Static files collected at build time in hms_app; served from /src/collected_static/hms/
COPY --from=django-static /src/hms_app/collected_static /src/collected_static

RUN chown -R $APP_USER:$APP_USER /src && chmod -R 755 /src && \
        chown -R $APP_USER:$APP_USER /var/cache/nginx && \
        chown -R $APP_USER:$APP_USER /var/log/nginx && \
        chown -R $APP_USER:$APP_USER /etc/nginx/conf.d

RUN touch /var/run/nginx.pid && \
        chown -R $APP_USER:$APP_USER /var/run/nginx.pid

USER root

