
#!/usr/bin/env bash

set -euo pipefail

CHARTS_DIR="./charts"

GITEA_URL="https://git.homeserver.local/api/packages/devopsfaith/helm/api/charts"

# Chart versions
declare -A VERSIONS=(
    [grafana]="10.5.15"
    [promtail]="6.17.1"
    [victoria-metrics-cluster]="0.53.0"
    [victoria-metrics-agent]="0.50.0"
    [vault]="0.35.0"
    [vault-secrets-operator]="2.0.0"
)

# Chart groups
declare -A CHART_GROUPS=(
    [monitoring]="grafana promtail victoria-metrics-cluster victoria-metrics-agent"
    [vault]="vault vault-secrets-operator"
)

# Configure Vault repository
setup_vault_repository() {
    echo "Configuring HashiCorp repository..."

    helm repo add hashicorp \
        https://helm.releases.hashicorp.com \
        --force-update

    helm repo update hashicorp
}

# Configure Monitoring repositories
setup_monitoring_repositories() {
    echo "Configuring Monitoring repositories..."

    helm repo add grafana \
        https://grafana.github.io/helm-charts \
        --force-update

    helm repo add vm \
        https://victoriametrics.github.io/helm-charts \
        --force-update

    helm repo update grafana vm
}

# Pull charts
pull_charts() {
    local group="$1"

    if [[ -z "${CHART_GROUPS[$group]+x}" ]]; then
        echo "ERROR: Unknown group: $group"
        echo "Available groups: vault, monitoring"
        exit 1
    fi

    mkdir -p "$CHARTS_DIR"

    case "$group" in
        vault)
            setup_vault_repository
            ;;
        monitoring)
            setup_monitoring_repositories
            ;;
    esac

    for chart in ${CHART_GROUPS[$group]}; do
        local version="${VERSIONS[$chart]}"
        local repo

        case "$chart" in
            grafana|promtail)
                repo="grafana"
                ;;
            victoria-metrics-*)
                repo="vm"
                ;;
            vault|vault-secrets-operator)
                repo="hashicorp"
                ;;
        esac

        echo "Downloading ${repo}/${chart}:${version}..."

        helm pull "${repo}/${chart}" \
            --version "$version" \
            --destination "$CHARTS_DIR"
    done

    echo "Pull completed. Charts saved to ${CHARTS_DIR}/"
}

# Push all charts to Gitea
push_charts() {
    if [[ -z "${GITEA_USER:-}" || -z "${GITEA_PASSWORD:-}" ]]; then
        echo "ERROR: GITEA_USER and GITEA_PASSWORD must be set"
        exit 1
    fi

    if [[ ! -d "$CHARTS_DIR" ]]; then
        echo "ERROR: Directory ${CHARTS_DIR} does not exist"
        exit 1
    fi

    shopt -s nullglob
    local charts=("$CHARTS_DIR"/*.tgz)

    if [[ ${#charts[@]} -eq 0 ]]; then
        echo "No charts found in ${CHARTS_DIR}/"
        exit 0
    fi

    for chart in "${charts[@]}"; do
        local chart_name
        chart_name=$(basename "$chart")

        echo "Uploading ${chart_name}..."

        curl --fail-with-body --silent --show-error \
            --user "${GITEA_USER}:${GITEA_PASSWORD}" \
            --request POST \
            --upload-file "$chart" \
            "$GITEA_URL"

        echo "Uploaded: ${chart_name}"
    done

    echo "Push completed!"
}

# CLI
usage() {
    echo "Usage:"
    echo "  $0 --pull <vault|monitoring>"
    echo "  $0 --push all"
    exit 1
}

if [[ $# -ne 2 ]]; then
    usage
fi

ACTION="$1"
TARGET="$2"

case "$ACTION" in
    --pull)
        pull_charts "$TARGET"
        ;;
    --push)
        [[ "$TARGET" == "all" ]] || usage
        push_charts
        ;;
    *)
        usage
        ;;
esac

