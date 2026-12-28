get_argocd_admin_password:
	kubectl get secrets -n argocd argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

get_grafana_admin_password:
	kubectl get secrets -n monitoring monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 -d

install_ingress:
	helm upgrade -i ingress-nginx ingress-nginx/ingress-nginx -n devops --version 4.15.1 -f ./ingress-nginx/values.yaml

install_argocd:
	helm upgrade -i argo-cd argo/argo-cd -n argocd --version 10.10.5 --values ./argocd/argo-cd.yaml

install_openebs:
	helm upgrade -i openebs openebs/openebs --version 4.6.2 -f openebs/openebs.yaml -n openebs

install_cilium:
	helm upgrade -i cilium cilium/cilium --version 1.20.5 --namespace kube-system -f ./cilium/values.yaml

