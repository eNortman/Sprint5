#!/bin/sh

kubectl apply -f ../01-create-namespace.yaml

kubectl apply -f ../gatekeeper/constraint-templates/
kubectl apply -f ../gatekeeper/constraints/

echo \\n
echo -- insecure ---
kubectl apply -f ../insecure-manifest/ --dry-run=server

echo \\n
echo  -- secure ---
kubectl apply -f ../secure-manifest/ --dry-run=server