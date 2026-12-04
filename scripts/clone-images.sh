#!/usr/bin/env bash
set -euo pipefail

DEST_REGISTRY="git.homeserver.local"
DEST_NAMESPACE="devopsfaith"

images=(
  # my dev
  "docker:29-cli"
  "golang:1.26.10"
  "alpine/helm:3.20.2"
  # grafana
  "docker.io/library/busybox:1.31.1"
  "docker.io/curlimages/curl:8.9.1"
  "docker.io/grafana/grafana:12.3.1"
  "registry.k8s.io/ingress-nginx/kube-webhook-certgen:v1.6.9"
  "grafana/promtail:3.5.1"
  "coredns/coredns:1.15.0"
  "registry.k8s.io/ingress-nginx/controller:v1.15.1"
  "registry.k8s.io/ingress-nginx/kube-webhook-certgen:v1.6.9"
  "ghcr.io/dexidp/dex:v2.46.0"
  "redis:8.6.4-alpine"
  "docker.io/rancher/local-path-provisioner:v0.0.37"
  "quay.io/argoproj/argocd:v3.5.5"
  # victoriametrics
  "docker.io/victoriametrics/vminsert:v1.154.0-cluster"
  "docker.io/victoriametrics/vmselect:v1.154.0-cluster"
  "docker.io/victoriametrics/vmstorage:v1.154.0-cluster"
  "docker.io/victoriametrics/vmagent:v1.154.0"
)

for source in "${images[@]}"; do
  # Split off any digest, then use the tag portion for the destination name.
  source_without_digest="${source%%@*}"
  image_path="${source_without_digest#*/}"
  destination="${DEST_REGISTRY}/${DEST_NAMESPACE}/${image_path}"

  echo "Pulling  ${source}"
  docker pull "$source"

  echo "Tagging  ${destination}"
  docker tag "$source" "$destination"

  echo "Pushing  ${destination}"
  docker push "$destination"
done
