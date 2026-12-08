FROM alpine:3.22
RUN apk add --no-cache openssh git docker-cli docker-cli-compose
COPY start.sh /start.sh
ENTRYPOINT ["/bin/sh", "/start.sh"]
