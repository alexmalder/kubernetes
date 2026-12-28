# git.homeserver.local/devopsfaith/ubuntu:26.04
FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

# First update using the original Ubuntu repositories
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        openssl \
        curl \
        wget \
        gnupg \
        git \
        dnsutils \
        net-tools && \
    update-ca-certificates

# Configure Yandex mirrors
COPY ./ubuntu.sources /etc/apt/sources.list.d/ubuntu.sources

# Update using Yandex
RUN apt-get clean && \
    apt-get update && \
    rm -rf /var/lib/apt/lists/*

CMD ["/bin/bash"]
