#!/usr/bin/env bash
# Lab 01: the silent shop
#   ./setup.sh          create the lab, or reset it to the broken state
#   ./setup.sh cleanup  remove it
# Everything lives in the namespace lab-01.
set -euo pipefail

NS=lab-01
MARK=home-lab-exercise
P1='RkxBR3twb2RzLWdldC0='
P2='dGhlLXBvZC1wb3J0LW5vdC10aGUtc2VydmljZS1wb3J0fQ=='

confirm() {
  echo "Context: $(kubectl config current-context)"
  echo "Server:  $(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"
  echo "Nodes:   $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}')"
  echo
  local answer=""
  read -r -p "Is this your HOME LAB cluster? Type 'lab' to $1: " answer || true
  if [ "$answer" != "lab" ]; then
    echo "Stopped. Nothing was changed."
    exit 1
  fi
}

# Only ever touch a namespace this script made.
owned() {
  [ "$(kubectl get ns "$NS" -o jsonpath="{.metadata.labels.$MARK}" 2>/dev/null || true)" = "true" ]
}
exists() { [ -n "$(kubectl get ns "$NS" --ignore-not-found -o name)" ]; }

if [ "${1:-}" = "cleanup" ]; then
  if ! exists; then echo "Nothing to clean up."; exit 0; fi
  if ! owned; then echo "Namespace $NS was not made by this script. Stopping."; exit 1; fi
  confirm "delete namespace $NS"
  kubectl delete ns "$NS"
  exit 0
elif [ -n "${1:-}" ]; then
  echo "Usage: $0 [cleanup]"; exit 1
fi

confirm "create the lab in namespace $NS"

if exists; then
  if ! owned; then echo "Namespace $NS already exists and was not made by this script. Stopping."; exit 1; fi
  echo "Resetting the lab to its starting state..."
  kubectl -n "$NS" delete netpol,deploy,svc --all
else
  kubectl create ns "$NS"
  kubectl label ns "$NS" "$MARK=true"
fi

kubectl apply -f - <<YAML
apiVersion: v1
kind: Secret
metadata: {name: web-data, namespace: $NS}
data: {part: "$P1"}
---
apiVersion: v1
kind: Secret
metadata: {name: orders-data, namespace: $NS}
data: {part: "$P2"}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders, namespace: $NS}
spec:
  replicas: 2
  selector: {matchLabels: {app: orders}}
  template:
    metadata: {labels: {app: orders}}
    spec:
      automountServiceAccountToken: false
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: orders
        image: busybox:1.37.0-musl
        command: ["sh", "-c", 'mkdir -p /tmp/www && printf %s "\$PART" > /tmp/www/index.html && exec httpd -f -p 8080 -h /tmp/www']
        env:
        - name: PART
          valueFrom: {secretKeyRef: {name: orders-data, key: part}}
        ports: [{name: http, containerPort: 8080}]
        readinessProbe: {tcpSocket: {port: http}}
        resources:
          requests: {cpu: 10m, memory: 8Mi}
          limits: {memory: 32Mi}
---
apiVersion: v1
kind: Service
metadata: {name: orders, namespace: $NS}
spec:
  selector: {app: orders}
  ports: [{name: http, port: 80, targetPort: http}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: reports, namespace: $NS}
spec:
  selector: {matchLabels: {app: reports}}
  template:
    metadata: {labels: {app: reports}}
    spec:
      automountServiceAccountToken: false
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: reports
        image: busybox:1.37.0-musl
        command: ["sh", "-c", "mkdir -p /tmp/www && echo reports > /tmp/www/index.html && exec httpd -f -p 8080 -h /tmp/www"]
        ports: [{name: http, containerPort: 8080}]
        readinessProbe: {tcpSocket: {port: http}}
        resources:
          requests: {cpu: 10m, memory: 8Mi}
          limits: {memory: 32Mi}
---
apiVersion: v1
kind: Service
metadata: {name: reports, namespace: $NS}
spec:
  selector: {app: reports}
  ports: [{name: http, port: 80, targetPort: http}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny, namespace: $NS}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: orders-ingress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: orders}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: web}}}]
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: reports-ingress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: reports}}
  policyTypes: [Ingress]
  ingress:
  - ports: [{protocol: TCP, port: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: web-egress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: web}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: orders}}}]
    ports: [{protocol: TCP, port: 80}]
YAML

kubectl -n "$NS" rollout status deploy/orders --timeout=180s
kubectl -n "$NS" rollout status deploy/reports --timeout=180s

kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web, namespace: $NS}
spec:
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 1
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: web
        image: busybox:1.37.0-musl
        env:
        - name: PART
          valueFrom: {secretKeyRef: {name: web-data, key: part}}
        command:
        - sh
        - -c
        - |
          while true; do
            if out=\$(timeout 20 wget -T 5 -qO- http://orders 2>&1); then
              if timeout 20 wget -T 3 -qO- http://reports >/dev/null 2>&1; then
                echo "\$(date +%T) orders OK, but web can also reach reports. Too open, no flag."
              else
                echo "\$(date +%T) orders OK: \$PART\$out"
              fi
            else
              echo "\$(date +%T) ERROR calling http://orders: \${out:-timed out}"
            fi
            sleep 5
          done
        resources:
          requests: {cpu: 10m, memory: 8Mi}
          limits: {memory: 32Mi}
YAML
kubectl -n "$NS" rollout status deploy/web --timeout=180s

echo
echo "Lab 01 is ready. Start here:"
echo "  kubectl -n $NS logs deploy/web -f"
