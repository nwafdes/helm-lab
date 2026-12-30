#!/usr/bin/env bash
# Lab NN: short name
#   setup.sh          create the lab, or reset it
#   setup.sh cleanup  remove it
# Copy this file, set NS, and replace the part marked LAB.
set -euo pipefail
NS=lab-NN
MARK=home-lab-exercise
confirm() {
  echo "Context: $(kubectl config current-context)"
  echo "Server:  $(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"
  echo "Nodes:   $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}')"
  local answer=""
  read -r -p "Is this your HOME LAB cluster? Type 'lab' to $1: " answer || true
  if [ "$answer" != "lab" ]; then echo "Stopped. Nothing was changed."; exit 1; fi
}

# Only ever touch a namespace this script made.
exists() { [ -n "$(kubectl get ns "$NS" --ignore-not-found -o name)" ]; }
owned() {
  [ "$(kubectl get ns "$NS" -o jsonpath="{.metadata.labels.$MARK}")" = "true" ] && return
  echo "Namespace $NS was not made by this script. Stopping."; exit 1
}

if [ "${1:-}" = "cleanup" ]; then
  if ! exists; then echo "Nothing to clean up."; exit 0; fi
  owned
  confirm "delete namespace $NS"
  kubectl delete ns "$NS"
  exit 0
elif [ -n "${1:-}" ]; then
  echo "Usage: $0 [cleanup]"; exit 1
fi

confirm "create the lab in namespace $NS, or reset it and lose your work in it"
if exists; then
  owned
  echo "Resetting the lab to its starting state..."
  kubectl -n "$NS" delete ingress,netpol,deploy,svc,secret --all
else
  kubectl create ns "$NS"
  kubectl label ns "$NS" "$MARK=true"
fi

# LAB: apply the objects here. Each container needs a pinned small image,
# requests, a memory limit, runAsNonRoot and automountServiceAccountToken: false.
# Keep parts of the flag base64-encoded in Secrets, in different pods if you can.
# If the lab uses any other kind, add it to the reset above.
echo "This is the template, not a lab."
exit 1
