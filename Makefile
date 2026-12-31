install_argocd:
	helm upgrade -i argo-cd argo/argo-cd -n argocd --version 10.10.5 --values ./argocd/argo-cd.yaml --history-max 3

install_cilium:
	helm upgrade -i cilium cilium/cilium --version 1.20.5 --namespace kube-system -f ./cilium/values.yaml --history-max 3
