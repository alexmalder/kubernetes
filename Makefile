setup_local_path:
	kubectl apply -f local-path-storage.yaml
	kubectl patch storageclass local-path -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'

generate_cert:
	openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout homeserver.key -out homeserver.crt -subj "/CN=*.homeserver.local" -addext "subjectAltName = DNS:*.homeserver.local"

create_cert_secret:
	kubectl create secret tls argocd-server-tls --cert=./homeserver.crt --key=./homeserver.key -n argocd 

get_argocd_admin_password:
	kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

get_grafana_admin_password:
	kubectl get secrets -n vm grafana -o jsonpath="{.data.admin-password}" | base64 -d

