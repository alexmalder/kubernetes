FROM docker:29-cli

COPY ./homeserver.crt /usr/local/share/ca-certificates/homeserver.crt

RUN update-ca-certificates
