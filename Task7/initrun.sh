#!/bin/sh

minikube delete

mkdir -p ~/.minikube/files/etc/ssl/certs
cp ./audit-policy.yaml ~/.minikube/files/etc/ssl/certs/audit-policy.yaml

minikube start \
  --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml \
  --extra-config=apiserver.audit-log-path=-

echo "Installing RBAC for gatekeeper (see https://open-policy-agent.github.io/gatekeeper/website/docs/install/)..."
kubectl create clusterrolebinding cluster-admin-binding \
    --clusterrole cluster-admin \
    --user alx

echo "Installing gatekeeper ..."
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/v3.21.1/deploy/gatekeeper.yaml

echo "Pulling log ..."
kubectl logs -f kube-apiserver-minikube -n  kube-system --tail=10 | tee ./audit.log