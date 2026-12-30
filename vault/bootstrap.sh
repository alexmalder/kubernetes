#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="."

KUBERNETES_HOST="https://10.0.0.1:443"

: "${VAULT_ADDR:?VAULT_ADDR is not set}"
# use vault token for automated setup
#: "${VAULT_TOKEN:?VAULT_TOKEN is not set}"

export VAULT_ADDR
#export VAULT_TOKEN

# 1. Setup auth methods (userpass, kubernetes)

enable_auth() {
    local auth_path="$1"
    local auth_type="$2"

    if vault auth list -format=json | grep -q "\"${auth_path}/\""; then
        echo "Auth method ${auth_path} already enabled"
    else
        echo "Enabling auth method ${auth_path}"
        vault auth enable -path="${auth_path}" "${auth_type}"
    fi
}

setup_auth_methods() {
    echo "==> Configuring auth methods"

    enable_auth "userpass" "userpass"
    enable_auth "kubernetes" "kubernetes"
}

# 2. Setup Kubernetes auth backend

setup_kubernetes_auth_backend() {
    echo "==> Configuring Kubernetes auth backend"

    vault write auth/kubernetes/config \
        kubernetes_host="${KUBERNETES_HOST}"
}

# 3. Setup policies

setup_policies() {
    echo "==> Loading KV policies"

    vault policy write devops \
        "${SCRIPT_DIR}/policies/devops.hcl"

    vault policy write developers \
        "${SCRIPT_DIR}/policies/developers.hcl"

    echo "==> Loading VSO policies"

    vault policy write vso-devops \
        "${SCRIPT_DIR}/policies/vso-devops.hcl"

    vault policy write vso-developers \
        "${SCRIPT_DIR}/policies/vso-developers.hcl"

    vault policy write vso-argocd \
        "${SCRIPT_DIR}/policies/vso-argocd.hcl"
}

# 4. Create userpass users

create_user() {
    local username="$1"
    local password="$2"
    local policy="$3"

    vault write "auth/userpass/users/${username}" \
        password="${password}" \
        policies="${policy}"
}

create_users() {
    : "${DEVOPS_PASSWORD:?DEVOPS_PASSWORD is not set}"
    : "${DEVELOPER_PASSWORD:?DEVELOPER_PASSWORD is not set}"

    echo "==> Creating userpass users"

    create_user "devops" "${DEVOPS_PASSWORD}" "devops"
    create_user "developer" "${DEVELOPER_PASSWORD}" "developers"

    echo "==> Users created"
}

# 5. Setup Kubernetes auth roles

configure_role() {
    local role="$1"
    local namespace="$2"
    local policy="$3"

    vault write "auth/kubernetes/role/${role}" \
        bound_service_account_names="vso-reader" \
        bound_service_account_namespaces="${namespace}" \
        token_policies="${policy}" \
        token_ttl="1h" \
        token_max_ttl="4h"
}

setup_kubernetes_auth_roles() {
    echo "==> Configuring Kubernetes auth roles"

    configure_role "vso-devops" "devops" "vso-devops"
    configure_role "vso-developers" "developers" "vso-developers"
    configure_role "vso-argocd" "argocd" "vso-argocd"
}

# 6. Setup kv path

setup_kv_v2() {
    echo "==> Checking KV v2 secrets engine"

    if vault secrets list -format=json | grep -q '"kv/"'; then
        echo "KV secrets engine at path kv/ already enabled"
    else
        echo "Enabling KV v2 secrets engine at path kv/"
        vault secrets enable -path=kv kv-v2
    fi
}

# --------------------------------------------------
# Run stages
# --------------------------------------------------

run_all() {
    setup_auth_methods
    setup_kubernetes_auth_backend
    setup_policies
    create_users
    setup_kubernetes_auth_roles
    setup_kv_v2

    echo "==> Vault bootstrap completed successfully"
}

show_usage() {
    echo "Usage: $0 <stage>"
    echo ""
    echo "Available stages:"
    echo "  auth        Setup auth methods"
    echo "  kubernetes  Setup Kubernetes auth backend"
    echo "  policies    Load Vault policies"
    echo "  users       Create userpass users"
    echo "  roles       Setup Kubernetes auth roles"
    echo "  setup_kv    Setup kv-v2 engine for path kv"
    echo "  all         Run all stages"
}

main() {
    local stage="${1:-}"

    case "${stage}" in
        auth)
            setup_auth_methods
            ;;
        kubernetes)
            setup_kubernetes_auth_backend
            ;;
        policies)
            setup_policies
            ;;
        users)
            create_users
            ;;
        roles)
            setup_kubernetes_auth_roles
            ;;
        setup_kv)
            setup_kv_v2
            ;;
        all)
            run_all
            ;;
        *)
            show_usage
            exit 1
            ;;
    esac
}

main "$@"