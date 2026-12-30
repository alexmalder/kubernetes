install_ingress:
	helm upgrade -i ingress-nginx ingress-nginx/ingress-nginx -n devops --version 4.15.1 -f ./ingress-nginx/values.yaml --history-max 3

install_argocd:
	helm upgrade -i argo-cd argo/argo-cd -n argocd --version 10.10.5 --values ./argocd/argo-cd.yaml --history-max 3

install_openebs:
	helm upgrade -i openebs openebs/openebs --version 4.6.2 -f openebs/openebs.yaml -n openebs --history-max 3

install_cilium:
	helm upgrade -i cilium cilium/cilium --version 1.20.5 --namespace kube-system -f ./cilium/values.yaml --history-max 3
