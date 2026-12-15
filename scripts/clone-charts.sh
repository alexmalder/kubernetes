set -euo pipefail

CHART="bitnami/kafka"
COUNT=10
OUT_DIR="./vault-charts"

mkdir -p "$OUT_DIR"

# Update repo index to ensure versions are current
helm repo update

# Extract the top 10 chart versions (skipping header) and download each
helm search repo "$CHART" -l | awk 'NR>1 {print $2}' | head -n "$COUNT" | while read -r version; do
    echo "Downloading ${CHART} version ${version}..."
    helm pull "$CHART" --version "$version" --destination "$OUT_DIR"
done

echo "Done! Charts saved to ${OUT_DIR}/"
