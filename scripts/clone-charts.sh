#!/usr/bin/env bash

set -euo pipefail

CHARTS_DIR="./charts"
GITEA_URL="https://git.homeserver.local/api/packages/devopsfaith/helm/api/charts"

# Helm repositories
declare -A REPOS=(
    [grafana]="https://grafana.github.io/helm-charts"
    [vm]="https://victoriametrics.github.io/helm-charts"
    [hashicorp]="https://helm.releases.hashicorp.com"
    [ingress-nginx]="https://kubernetes.github.io/ingress-nginx"
    [argo]="https://argoproj.github.io/argo-helm"
    [openebs]="https://openebs.github.io/openebs"
    [cilium]="https://helm.cilium.io"
)

# Charts: repository/chart:version
declare -A CHART_GROUPS=(
    [monitoring]="
        grafana/grafana:10.5.15
        grafana/promtail:6.17.1
        vm/victoria-metrics-cluster:0.53.0
        vm/victoria-metrics-agent:0.50.0
    "
    [vault]="
        hashicorp/vault:0.35.0
        hashicorp/vault-secrets-operator:2.0.0
    "
    [infra]="
        ingress-nginx/ingress-nginx:4.15.1
        argo/argo-cd:10.10.5
        openebs/openebs:4.6.2
        cilium/cilium:1.20.5
    "
)

# Pull charts
pull_charts() {
    local group="$1"

    [[ -n "${CHART_GROUPS[$group]:-}" ]] || {
        echo "ERROR: Unknown group: $group"
        echo "Available groups: ${!CHART_GROUPS[*]}"
        exit 1
    }

    mkdir -p "$CHARTS_DIR"

    local -A added=()
    local -a repos=()

    # Add required repositories
    for item in ${CHART_GROUPS[$group]}; do
        repo="${item%%/*}"

        if [[ -z "${added[$repo]:-}" ]]; then
            helm repo add "$repo" "${REPOS[$repo]}" --force-update
            added[$repo]=1
            repos+=("$repo")
        fi
    done

    helm repo update "${repos[@]}"

    # Download charts
    for item in ${CHART_GROUPS[$group]}; do
        repo="${item%%/*}"
        chart_version="${item#*/}"
        chart="${chart_version%%:*}"
        version="${chart_version##*:}"

        echo "Downloading ${repo}/${chart}:${version}..."

        helm pull "${repo}/${chart}" \
            --version "$version" \
            --destination "$CHARTS_DIR"
    done

    echo "Pull completed: ${CHARTS_DIR}/"
}

# Push charts to Gitea
push_charts() {
    : "${GITEA_USER:?ERROR: GITEA_USER is not set}"
    : "${GITEA_PASSWORD:?ERROR: GITEA_PASSWORD is not set}"

    [[ -d "$CHARTS_DIR" ]] || {
        echo "ERROR: Directory ${CHARTS_DIR} does not exist"
        exit 1
    }

    shopt -s nullglob
    local charts=("$CHARTS_DIR"/*.tgz)

    [[ ${#charts[@]} -gt 0 ]] || {
        echo "No charts found in ${CHARTS_DIR}/"
        return 0
    }

    for chart in "${charts[@]}"; do
        echo "Uploading $(basename "$chart")..."

        curl --fail-with-body --silent --show-error \
            --user "${GITEA_USER}:${GITEA_PASSWORD}" \
            --request POST \
            --upload-file "$chart" \
            "$GITEA_URL"

        echo "Uploaded: $(basename "$chart")"
    done

    echo "Push completed!"
}

# CLI
usage() {
    echo "Usage:"
    echo "  $0 --pull <vault|monitoring|infra>"
    echo "  $0 --push all"
    exit 1
}

[[ $# -eq 2 ]] || usage

case "$1" in
    --pull)
        pull_charts "$2"
        ;;
    --push)
        [[ "$2" == "all" ]] || usage
        push_charts
        ;;
    *)
        usage
        ;;
esac

