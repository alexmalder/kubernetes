FROM alpine/helm:3.20.2

RUN apk add \
    ca-certificates \
    curl \
    git \
    bash

RUN helm plugin install https://github.com/databus23/helm-diff

ENTRYPOINT ["/bin/sh"]
