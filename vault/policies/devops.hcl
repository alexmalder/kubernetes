// 
path "kv/data/devops/*" {
  capabilities = [
    "create",
    "read",
    "update"
  ]
}

path "kv/metadata/devops/*" {
  capabilities = [
    "read",
    "list"
  ]
}
