#!/usr/bin/env bash
set -euo pipefail

DEST_REGISTRY="git.homeserver.local"
DEST_NAMESPACE="devopsfaith"

images=(
  # vault
  "hashicorp/vault:2.2.2"
  "hashicorp/vault-k8s:1.8.0"
  "hashicorp/vault-csi-provider:1.8.0"
  # core
  "coredns/coredns:1.15.0"
  "docker.io/openebs/provisioner-localpv:4.6.0"
  "docker.io/openebs/kubectl:1.25.15"
  "docker.io/openebs/linux-utils:4.6.0"
  "docker.io/rancher/local-path-provisioner:v0.0.37"
  # dev
  "docker:29-cli"
  "golang:1.26.10"
  "alpine/helm:3.20.2"
  # grafana
  "docker.io/library/busybox:1.31.1"
  "docker.io/curlimages/curl:8.9.1"
  "docker.io/grafana/grafana:12.3.1"
  "grafana/promtail:3.5.1"
  # ingress
  "registry.k8s.io/ingress-nginx/kube-webhook-certgen:v1.6.9"
  "registry.k8s.io/ingress-nginx/controller:v1.15.1"
  "registry.k8s.io/ingress-nginx/kube-webhook-certgen:v1.6.9"
  # argocd
  "ghcr.io/dexidp/dex:v2.46.0"
  "redis:8.6.4-alpine"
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
  sudo nerdctl pull "$source"

  echo "Tagging  ${destination}"
  sudo nerdctl tag "$source" "$destination"

  echo "Pushing  ${destination}"
  sudo nerdctl push "$destination"
done
