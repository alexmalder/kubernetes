#!/usr/bin/env bash
set -euo pipefail

DEST_REGISTRY="git.homeserver.local"
DEST_NAMESPACE="devopsfaith"

cilium=(
  "quay.io/cilium/cilium:v1.20.5"
  "quay.io/cilium/cilium-envoy:v1.39.6-1794557904-dee711ff0e84b106edd0abcdd71961af1b870359"
  "quay.io/cilium/operator-generic:v1.20.5"
  "quay.io/cilium/hubble-relay:v1.20.5"
  "quay.io/cilium/hubble-ui:v0.13.6"
  "quay.io/cilium/hubble-ui-backend:v0.13.6"
)

vault=(
  # vault helm chart
  "hashicorp/vault:2.2.2"
  "hashicorp/vault-k8s:1.8.0"
  "hashicorp/vault-csi-provider:1.8.0"
  # vault secrets operator helm chart
  "hashicorp/vault-secrets-operator:2.0.0"
  "hashicorp/vault-secrets-operator-csi:1.0.3"
  "registry.k8s.io/sig-storage/livenessprobe:v2.16.0"
  "registry.k8s.io/sig-storage/csi-node-driver-registrar:v2.14.0"
)

core=(
  "coredns/coredns:1.15.0"
  "docker.io/openebs/provisioner-localpv:4.6.0"
  "docker.io/openebs/kubectl:1.25.15"
  "docker.io/openebs/linux-utils:4.6.0"
  "docker.io/rancher/local-path-provisioner:v0.0.37"
)

dev=(
  #"docker:29-cli"
  "golang:1.26.10"
  "alpine/helm:3.20.2"
  "ubuntu:26.04"
  "alpine:3.24"
)

grafana=(
  "docker.io/library/busybox:1.31.1"
  "docker.io/curlimages/curl:8.9.1"
  "docker.io/grafana/grafana:12.3.1"
  "grafana/promtail:3.5.1"
)

ingress=(
  "registry.k8s.io/ingress-nginx/kube-webhook-certgen:v1.6.9"
  "registry.k8s.io/ingress-nginx/controller:v1.15.1"
)

argocd=(
  "ghcr.io/dexidp/dex:v2.46.0"
  "redis:8.6.4-alpine"
  "quay.io/argoproj/argocd:v3.5.5"
)

victoriametrics=(
  "docker.io/victoriametrics/vminsert:v1.154.0-cluster"
  "docker.io/victoriametrics/vmselect:v1.154.0-cluster"
  "docker.io/victoriametrics/vmstorage:v1.154.0-cluster"
  "docker.io/victoriametrics/vmagent:v1.154.0"
)

all=(
  "${cilium[@]}"
  "${vault[@]}"
  "${core[@]}"
  "${dev[@]}"
  "${grafana[@]}"
  "${ingress[@]}"
  "${argocd[@]}"
  "${victoriametrics[@]}"
)

AVAILABLE_LISTS="cilium vault core dev grafana ingress argocd victoriametrics all"

usage() {
  echo "Usage: $0 --list <name>"
  echo "Available lists: ${AVAILABLE_LISTS}"
  exit 1
}

LIST_NAME=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list)
      [[ -z "${2:-}" ]] && usage
      LIST_NAME="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown option: $1"
      usage
      ;;
  esac
done

if [[ -z "$LIST_NAME" ]] || [[ ! " $AVAILABLE_LISTS " =~ " $LIST_NAME " ]]; then
  echo "Error: invalid or missing --list argument."
  usage
fi

declare -n selected_images="$LIST_NAME"

for source in "${selected_images[@]}"; do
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

