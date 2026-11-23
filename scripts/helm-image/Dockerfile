FROM alpine/helm:3.20.2

RUN apk add \
    ca-certificates \
    curl \
    git \
    bash

RUN curl -L "https://dl.k8s.io/release/v1.37.0/bin/linux/amd64/kubectl" -o /usr/local/bin/kubectl &&\
    chmod +x /usr/local/bin/kubectl &&\
    helm plugin install https://github.com/databus23/helm-diff
