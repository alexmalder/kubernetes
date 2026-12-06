# kubernetes

## nixos kubernetes components

1. etcd
2. flannel
3. kube-apiserver
4. kube-certmgr-bootstrap
5. kube-controller-mananger
6. kube-proxy
7. kube-scheduler
8. kubelet

## structure

### nixos

1. gitea (container registry, chartmuseum)
2. loki (kubernetes logs scraped with promtail from kubernetes)
3. vector (remote write)

### kubernetes low level

1. ingress-nginx
2. openebs
3. argocd

### kubernetes high level

1. grafana
2. promtail
3. victoria-metrics
4. vm-agent

## author

<alexmalder@outlook.com>
