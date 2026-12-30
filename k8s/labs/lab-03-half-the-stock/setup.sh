#!/usr/bin/env bash
set -euo pipefail
NS=lab-03
MARK=home-lab-exercise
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
if exists; then
  owned
  echo "Resetting the lab to its starting state..."
  kubectl -n "$NS" delete netpol,deploy,svc --all
else
  kubectl create ns "$NS"
  kubectl label ns "$NS" "$MARK=true"
fi
server() {
  cat <<YAML
apiVersion: v1
kind: Secret
metadata: {name: inventory-$1, namespace: $NS}
data: {part: "$3"}
---
apiVersion: v1
kind: Service
metadata: {name: admin-$1, namespace: $NS}
spec:
  selector: {app: inventory, version: $1}
  ports: [{port: 80, targetPort: admin}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: inventory-$1, namespace: $NS}
spec:
  selector: {matchLabels: {app: inventory, version: $1}}
  template:
    metadata: {labels: {app: inventory, version: $1}}
    spec:
      automountServiceAccountToken: false
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: inventory
        image: busybox:1.37.0-musl
        command:
        - sh
        - -c
        - |
          mkdir -p /tmp/w /tmp/a
          echo "stock-$1 \$PART" > /tmp/w/index.html
          echo "admin-$1" > /tmp/a/index.html
          httpd -p 9000 -h /tmp/a
          exec httpd -f -p $2 -h /tmp/w
        env: [{name: PART, valueFrom: {secretKeyRef: {name: inventory-$1, key: part}}}]
        ports: [{name: api, containerPort: $2}, {name: admin, containerPort: 9000}]
        readinessProbe: {tcpSocket: {port: api}}
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
---
YAML
}
{
  server v1 8080 b25lLW5hbWUt
  server v2 9090 dHdvLW51bWJlcnM=
  cat <<YAML
apiVersion: v1
kind: Service
metadata: {name: inventory, namespace: $NS}
spec:
  selector: {app: inventory}
  ports: [{port: 80, targetPort: api}]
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
metadata: {name: orders-egress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: orders}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: inventory}}}]
    ports: [{protocol: TCP, port: 8080}]
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
      podSelector: {matchLabels: {k8s-app: kube-dns}}
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: inventory-ingress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: inventory}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: orders}}}]
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: v1
kind: Secret
metadata: {name: orders, namespace: $NS}
data: {part: "RkxBR3s="}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders, namespace: $NS}
spec:
  selector: {matchLabels: {app: orders}}
  template:
    metadata: {labels: {app: orders}}
    spec:
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 1
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: orders
        image: busybox:1.37.0-musl
        env: [{name: PART, valueFrom: {secretKeyRef: {name: orders, key: part}}}]
        command:
        - sh
        - -c
        - |
          get() { timeout 4 wget -T 2 -qO- "http://\$1" 2>/dev/null; }
          while true; do
            ok=0; a=; b=; i=0
            while [ \$i -lt 12 ]; do
              i=\$((i+1))
              r=\$(get inventory) || r=
              case "\$r" in
                "stock-v1 "*) ok=\$((ok+1)); a=\${r#* };;
                "stock-v2 "*) ok=\$((ok+1)); b=\${r#* };;
              esac
            done
            m="\$(date +%T) \$ok of 12 calls to inventory went through."
            if [ \$ok -lt 12 ]; then echo "\$m"
            elif [ -z "\$a" ] || [ -z "\$b" ]; then echo "\$m But only one version answers, so no flag."
            elif get admin-v1 >/dev/null || get admin-v2 >/dev/null; then echo "\$m But orders can reach an admin port, so no flag."
            else echo "\$m \$PART\$a\$b}"; fi
            sleep 5
          done
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
YAML
} | kubectl apply -f -
for d in inventory-v1 inventory-v2 orders; do
  kubectl -n "$NS" rollout status "deploy/$d" --timeout=180s
done
echo
echo "Lab 03 is running. Start here:"
echo "  kubectl -n $NS logs deploy/orders -f"
