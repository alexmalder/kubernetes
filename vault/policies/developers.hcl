//
path "kv/data/developers/*" {
  capabilities = [
    "create",
    "read",
    "update"
  ]
}

path "kv/metadata/developers/*" {
  capabilities = [
    "read",
    "list"
  ]
}
