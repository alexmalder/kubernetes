# kubernetes

## in-progress

- namespace-user (kubernetes rbac)
- helm-deployment (default service)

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

### set default storage class

```bash
kubectl patch storageclass $STORAGE_CLASSNAME -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
```

### argocd add cluster

```bash
argocd cluster add development \
  --namespace development \
  --system-namespace development \
  --service-account development-user
```

## author

<alexmalder@outlook.com>
