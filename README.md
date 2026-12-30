# kubernetes

## helm charts in repo

- namespace-user: kubernetes rbac
- helm-deployment: default service
- vault-secrets-provider: automated vault-auth and vault-secret instances

## kubernetes low level

1. ingress-nginx
2. openebs
3. argocd
4. cilium

## kubernetes high level

1. grafana
2. promtail
3. victoria-metrics
4. vm-agent
5. vault
6. vault-secrets-operator

### set default storage class

```bash
kubectl patch storageclass $STORAGE_CLASSNAME -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
```

## argocd examples

### argocd add cluster

```bash
argocd cluster add development \
  --namespace development \
  --system-namespace development \
  --service-account development-user
```

### argocd project

```yaml
project: default
source:
  repoURL: https://github.com/alexmalder/kubernetes.git
  path: vault
  targetRevision: release
destination:
  server: https://kubernetes.default.svc
  namespace: vault
syncPolicy:
  automated:
    prune: true
    selfHeal: true
    enabled: true
```

## author

<alexmalder@outlook.com>
