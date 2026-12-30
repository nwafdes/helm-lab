#!/usr/bin/env bash
# Lab 02: the flaky checkout
#   ./setup.sh          create the lab, or reset it to the broken state
#   ./setup.sh cleanup  remove it
# Everything lives in the namespace lab-02.
set -euo pipefail
NS=lab-02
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

confirm "create the lab in namespace $NS"
if exists; then
  owned
  echo "Resetting the lab to its starting state..."
  kubectl -n "$NS" delete netpol,deploy,svc --all
else
  kubectl create ns "$NS"
  kubectl label ns "$NS" "$MARK=true"
fi

# server NAME APP VERSION PART
server() {
  cat <<YAML
apiVersion: v1
kind: Secret
metadata: {name: $1, namespace: $NS}
data: {part: "$4"}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $1, namespace: $NS}
spec:
  selector: {matchLabels: {app: $2, version: $3}}
  template:
    metadata: {labels: {app: $2, version: $3, tier: backend}}
    spec:
      automountServiceAccountToken: false
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: $2
        image: busybox:1.37.0-musl
        command: ["sh", "-c", 'mkdir -p /tmp/w && echo "$2-$3 \$PART" > /tmp/w/index.html && exec httpd -f -p 8080 -h /tmp/w']
        env: [{name: PART, valueFrom: {secretKeyRef: {name: $1, key: part}}}]
        ports: [{name: http, containerPort: 8080}]
        readinessProbe: {tcpSocket: {port: http}}
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
---
YAML
}

{
  server payments-v1 payments v1 bXVzdC1iZS1yaWdodC0=
  server payments-v2 payments v2 YW5kLWFsbG93ZWR9
  server audit audit v1 bm9uZQ==
  cat <<YAML
apiVersion: v1
kind: Service
metadata: {name: payments, namespace: $NS}
spec:
  selector: {tier: backend}
  ports: [{name: http, port: 80, targetPort: http}]
---
apiVersion: v1
kind: Service
metadata: {name: audit, namespace: $NS}
spec:
  selector: {app: audit}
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
metadata: {name: checkout-egress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: checkout}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: payments}}}]
    ports: [{protocol: TCP, port: 8080}]
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
      podSelector: {matchLabels: {k8s-app: kube-dns}}
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: payments-ingress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: payments, version: v1}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: checkout}}}]
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: audit-ingress, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: audit}}
  policyTypes: [Ingress]
  ingress:
  - ports: [{protocol: TCP, port: 8080}]
YAML
} | kubectl apply -f -

for d in payments-v1 payments-v2 audit; do kubectl -n "$NS" rollout status "deploy/$d" --timeout=180s; done

kubectl apply -f - <<YAML
apiVersion: v1
kind: Secret
metadata: {name: checkout, namespace: $NS}
data: {part: "RkxBR3tldmVyeS1lbmRwb2ludC0="}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: checkout, namespace: $NS}
spec:
  selector: {matchLabels: {app: checkout}}
  template:
    metadata: {labels: {app: checkout}}
    spec:
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 1
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: checkout
        image: busybox:1.37.0-musl
        env: [{name: PART, valueFrom: {secretKeyRef: {name: checkout, key: part}}}]
        command:
        - sh
        - -c
        - |
          while true; do
            ok=0; a=; b=; i=0
            while [ \$i -lt 12 ]; do
              i=\$((i+1))
              r=\$(timeout 5 wget -T 3 -qO- http://payments 2>/dev/null) || r=
              case "\$r" in
                "payments-v1 "*) ok=\$((ok+1)); a=\${r#* };;
                "payments-v2 "*) ok=\$((ok+1)); b=\${r#* };;
              esac
            done
            m="\$(date +%T) \$ok of 12 payments went through."
            if [ \$ok -lt 12 ]; then echo "\$m"
            elif [ -z "\$a" ] || [ -z "\$b" ]; then echo "\$m But payments-v1 and payments-v2 must both serve, no flag."
            elif timeout 5 wget -T 3 -qO- http://audit >/dev/null 2>&1; then echo "\$m But checkout can reach audit, no flag."
            else echo "\$m \$PART\$a\$b"
            fi
            sleep 5
          done
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
YAML
kubectl -n "$NS" rollout status deploy/checkout --timeout=180s
echo
echo "Lab 02 is ready. Start here:"
echo "  kubectl -n $NS logs deploy/checkout -f"
