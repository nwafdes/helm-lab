#!/usr/bin/env bash
set -euo pipefail
NS=lab-06
HOST=cinema.lab-06.internal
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
confirm "create the lab in namespace $NS, or reset it and lose your work in it"
CLASS=$(kubectl get ingressclass -o jsonpath='{range .items[?(@.spec.controller=="k8s.io/ingress-nginx")]}{.metadata.name}{"\n"}{end}' | head -n1)
GW=$(kubectl get svc -A -l app.kubernetes.io/name=ingress-nginx,app.kubernetes.io/component=controller \
  -o jsonpath='{range .items[*]}{.metadata.name}.{.metadata.namespace} {.spec.ports[*].name}{"\n"}{end}' | awk '$2=="http"{print $1}' | head -n1)
if [ -z "$CLASS" ] || [ -z "$GW" ]; then echo "ingress-nginx was not found. Nothing was changed."; exit 1; fi
if exists; then
  owned
  echo "Resetting the lab to its starting state..."
  kubectl -n "$NS" delete ingress,netpol,job,deploy,pod,svc,secret,configmap --all
else
  kubectl create ns "$NS"
  kubectl label ns "$NS" "$MARK=true"
fi
app() {
  cat <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: $1, namespace: $NS}
data:
  nginx.conf: |
    worker_processes 1;
    pid /tmp/nginx.pid;
    error_log /dev/stderr warn;
    events { worker_connections 128; }
    http {
      default_type text/plain;
      access_log off;
      client_body_temp_path /tmp/body;
      proxy_temp_path /tmp/proxy;
      fastcgi_temp_path /tmp/fastcgi;
      uwsgi_temp_path /tmp/uwsgi;
      scgi_temp_path /tmp/scgi;
      server {
        listen 8080;
        location ~ "^($2)$" { return 200 "$1 received \$request_uri"; }
        location / { return 404 "$1 received \$request_uri"; }
      }
    }
---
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
        image: nginx:1.28.0-alpine
        command: ["nginx", "-g", "daemon off;"]
        ports: [{name: http, containerPort: 8080}]
        readinessProbe: {tcpSocket: {port: http}}
        resources: {requests: {cpu: 10m, memory: 16Mi}, limits: {memory: 48Mi}}
        volumeMounts: [{name: conf, mountPath: /etc/nginx/nginx.conf, subPath: nginx.conf}]
      volumes: [{name: conf, configMap: {name: $1}}]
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
  app front '/|/filmmakers|/barista'
  app films '/film/[0-9]+|/posters/archive/[0-9]+'
  app bar '/bar|/bar/menu'
  app seats '/|/[0-9]+|/[0-9]+/[0-9]+'
  app posters '/|/[0-9]+|/[0-9]+/large'
} | kubectl apply -f -
for d in front films bar seats posters; do kubectl -n "$NS" rollout status "deploy/$d" --timeout=180s; done
kubectl apply -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: main, namespace: $NS}
spec:
  ingressClassName: $CLASS
  rules:
  - host: $HOST
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: front, port: {name: http}}}}
      - {path: /film, pathType: Prefix, backend: {service: {name: films, port: {name: http}}}}
      - {path: /posters/archive, pathType: Prefix, backend: {service: {name: films, port: {name: http}}}}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: bar, namespace: $NS}
spec:
  ingressClassName: $CLASS
  rules:
  - host: $HOST
    http:
      paths:
      - {path: "/bar(/|$)", pathType: ImplementationSpecific, backend: {service: {name: bar, port: {name: http}}}}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: booking
  namespace: $NS
  annotations: {nginx.ingress.kubernetes.io/rewrite-target: "/\$2"}
spec:
  ingressClassName: $CLASS
  rules:
  - host: $HOST
    http:
      paths:
      - {path: "/seats(/|$)(.*)", pathType: ImplementationSpecific, backend: {service: {name: seats, port: {name: http}}}}
      - {path: "/posters(/|$)([^/]*)", pathType: ImplementationSpecific, backend: {service: {name: posters, port: {name: http}}}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: visitor, namespace: $NS}
spec:
  selector: {matchLabels: {app: visitor}}
  template:
    metadata: {labels: {app: visitor}}
    spec:
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 1
      securityContext: {runAsNonRoot: true, runAsUser: 65534}
      containers:
      - name: visitor
        image: nginx:1.28.0-alpine
        env: [{name: GW, value: "$GW"}]
        command:
        - sh
        - -c
        - |
          ask() { curl -s -m 5 -w ' %{http_code}' -H "Host: \$1" "http://\$2\$3" || echo " no answer"; }
          show() { printf '  %-24s %s\n' "\$1" "\$2"; }
          until ask $HOST "\$GW" / | grep -q '^front ' && ask $HOST "\$GW" /seats | grep -q '^seats ' && ask $HOST "\$GW" /bar | grep -q '^bar '; do
            echo "waiting for the Ingresses"; sleep 5
          done
          sleep 5
          while true; do
            echo "\$(date +%T) through the Ingress"
            for p in /film/7 /filmmakers /barista /bar/menu /seats /seats/4/12 /Seats/4 /posters/9/large /posters/archive/2019; do
              show "\$p" "\$(ask $HOST "\$GW" "\$p")"
            done
            echo "  straight to the Service"
            show seats/seats/4/12 "\$(ask seats seats /seats/4/12)"
            show front/filmmakers "\$(ask front front /filmmakers)"
            sleep 30
          done
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
YAML
kubectl -n "$NS" rollout status deploy/visitor --timeout=180s
echo
echo "Lab 06 is ready. Compare this with your predictions:"
echo "  kubectl -n $NS logs deploy/visitor -f"
