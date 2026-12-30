#!/usr/bin/env bash
set -euo pipefail
NS=lab-04
MARK=home-lab-exercise
HOST=shop.lab-04.internal
confirm() {
  echo "Context: $(kubectl config current-context)"
  echo "Server:  $(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"
  echo "Nodes:   $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}')"
  local answer=""
  read -r -p "Is this your HOME LAB cluster? Type 'lab' to $1: " answer || true
  if [ "$answer" != "lab" ]; then echo "Stopped. Nothing was changed."; exit 1; fi
}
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
confirm "create the lab in namespace $NS"
CLASS=$(kubectl get ingressclass -o jsonpath='{range .items[?(@.spec.controller=="k8s.io/ingress-nginx")]}{.metadata.name}{"\n"}{end}' | head -n1)
GW=$(kubectl get svc -A -l app.kubernetes.io/name=ingress-nginx,app.kubernetes.io/component=controller \
  -o jsonpath='{range .items[*]}{.metadata.name}.{.metadata.namespace} {.spec.ports[*].name}{"\n"}{end}' | awk '$2=="http"{print $1}' | head -n1)
if [ -z "$CLASS" ] || [ -z "$GW" ]; then echo "ingress-nginx was not found. Nothing was changed."; exit 1; fi
if exists; then
  owned
  echo "Resetting the lab to its starting state..."
  kubectl -n "$NS" delete ingress,deploy,svc --all
else
  kubectl create ns "$NS"
  kubectl label ns "$NS" "$MARK=true"
fi
server() {
  cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $1, namespace: $NS}
spec:
  selector: {matchLabels: {app: $1}}
  template:
    metadata: {labels: {app: $1}}
    spec:
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 1
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: $1
        image: busybox:1.37.0-musl
        command: ["sh", "-c", "mkdir -p /tmp/w && cd /tmp/w && $2 && exec httpd -f -p 8080 -h /tmp/w"]
        ports: [{name: http, containerPort: 8080}]
        readinessProbe: {tcpSocket: {port: http}}
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
---
apiVersion: v1
kind: Service
metadata: {name: $1, namespace: $NS}
spec:
  selector: {app: $1}
  ports: [{name: http, port: 80, targetPort: http}]
---
YAML
}
{
  server storefront "echo home page > index.html && echo order history > cart-history && echo ink cartridges > cartridges"
  server cart "echo your cart > cart"
  server reviews "echo latest reviews > index.html && echo review number 42 > 42"
} | kubectl apply -f -
for d in storefront cart reviews; do kubectl -n "$NS" rollout status "deploy/$d" --timeout=180s; done
kubectl apply -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: store, namespace: $NS}
spec:
  ingressClassName: $CLASS
  rules:
  - host: $HOST
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: storefront, port: {name: http}}}}
      - {path: /cart, pathType: Prefix, backend: {service: {name: cart, port: {name: http}}}}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: reviews
  namespace: $NS
  annotations: {nginx.ingress.kubernetes.io/rewrite-target: "/\$1"}
spec:
  ingressClassName: $CLASS
  rules:
  - host: $HOST
    http:
      paths:
      - {path: "/reviews(/|$)(.*)", pathType: ImplementationSpecific, backend: {service: {name: reviews, port: {name: http}}}}
---
apiVersion: v1
kind: Secret
metadata: {name: shopper, namespace: $NS}
data: {done: "RkxBR3tvbmUtcmVnZXgtcnVsZXMtdGhlLXdob2xlLWhvc3R9"}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: shopper, namespace: $NS}
spec:
  selector: {matchLabels: {app: shopper}}
  template:
    metadata: {labels: {app: shopper}}
    spec:
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 1
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: shopper
        image: busybox:1.37.0-musl
        env:
        - {name: DONE, valueFrom: {secretKeyRef: {name: shopper, key: done}}}
        - {name: GW, value: "$GW"}
        command:
        - sh
        - -c
        - |
          page() {
            r=\$(timeout 5 wget -T 3 -qO- --header "Host: $HOST" "http://\$GW\$1" 2>&1) || r="error: \${r##*: }"
            if [ "\$r" = "\$2" ]; then ok=\$((ok+1)); else echo "  \$1  wanted '\$2', got '\$r'"; fi
          }
          while true; do
            ok=0
            echo "\$(date +%T) visiting $HOST"
            page / "home page"
            page /cart "your cart"
            page /cart-history "order history"
            page /cartridges "ink cartridges"
            page /reviews "latest reviews"
            page /reviews/42 "review number 42"
            if [ \$ok -eq 6 ]; then echo "  6 of 6 pages right. \$DONE"; else echo "  \$ok of 6 pages right."; fi
            sleep 10
          done
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
YAML
kubectl -n "$NS" rollout status deploy/shopper --timeout=180s
echo
echo "Lab 04 is ready. Start here:"
echo "  kubectl -n $NS logs deploy/shopper -f"
