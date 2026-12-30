# List the root of the kv mount
path "kv/metadata/" {
  capabilities = ["list"]
}

# List secrets inside devops
path "kv/metadata/devops" {
  capabilities = ["list", "read", "delete"]
}

path "kv/metadata/devops/*" {
  capabilities = ["list", "read", "delete"]
}

# Create, read, update, and delete secrets
path "kv/data/devops" {
  capabilities = ["create", "read", "update", "delete"]
}

path "kv/data/devops/*" {
  capabilities = ["create", "read", "update", "delete"]
}

# Allow the Vault UI to discover the secrets engine
path "sys/internal/ui/mounts/kv" {
  capabilities = ["read"]
}