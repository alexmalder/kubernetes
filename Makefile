generate_cert:
	openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
		-keyout homeserver.key \
		-out homeserver.crt \
		-subj "/CN=*.homeserver.local" \
		-addext "subjectAltName = DNS:*.homeserver.local"

create_cert_secret:
	kubectl create secret tls argocd-server-tls --cert=./homeserver.crt --key=./homeserver.key -n argocd 

get_argocd_admin_password:
	kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

get_grafana_admin_password:
	kubectl get secrets -n monitoring grafana -o jsonpath="{.data.admin-password}" | base64 -d

install_ingress:
	helm upgrade -i ingress-nginx ingress-nginx/ingress-nginx -n ingress-nginx --version 4.15.1 -f ./ingress-nginx/values.yaml

install_argocd:
	helm upgrade -i argo-cd argo/argo-cd -n argocd --version 10.10.5 --values ./argocd/argo-cd.yaml

install_openebs:
	helm upgrade -i openebs openebs/openebs --version 4.6.2 -f openebs/openebs.yaml -n openebs

install_cillium:
	helm upgrade -i cilium cilium/cilium --version 1.20.5 --namespace kube-system -f ./cilium/values.yaml

