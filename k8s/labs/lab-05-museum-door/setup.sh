#!/usr/bin/env bash
# Lab 05: the museum door
#   setup.sh          create the lab, or reset it
#   setup.sh cleanup  remove it
set -euo pipefail
NS=lab-05
HOST=museum.lab-05.internal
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

# app NAME: a Deployment, a Service and a ConfigMap. The routes come from stdin.
app() {
  local routes; routes=$(sed 's/^/        /')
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
      log_format app '$1 got "\$request_method \$request_uri" and answered \$status';
      access_log /dev/stdout app;
      client_body_temp_path /tmp/body;
      proxy_temp_path /tmp/proxy;
      fastcgi_temp_path /tmp/fastcgi;
      uwsgi_temp_path /tmp/uwsgi;
      scgi_temp_path /tmp/scgi;
      server {
        listen 8080;
$routes
        location / { return 404 "$1 has no page \$request_uri\n"; }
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
  app site <<'R'
location = / { return 200 "welcome\n"; }
location = /mapmakers { return 200 "meet the mapmakers\n"; }
R
  app map <<'R'
location = /map { return 200 "museum map\n"; }
location ~ ^/map/floor/([0-9]+)$ { return 200 "map of floor $1\n"; }
R
  app tickets <<'R'
location = /desk/ { return 200 "ticket desk\n"; }
location ~ ^/desk/([0-9]+)$ { return 200 "ticket $1\n"; }
R
  app gallery <<'R'
location ~ ^/painting/([0-9]+)/room/([0-9]+)$ { return 200 "painting $1 in room $2\n"; }
R
} | kubectl apply -f -
for d in site map tickets gallery; do kubectl -n "$NS" rollout status "deploy/$d" --timeout=180s; done

kubectl apply -f - <<YAML
apiVersion: v1
kind: Secret
metadata: {name: visitor, namespace: $NS}
data: {done: "RkxBR3t0aGUtcG9kLXNlZXMtdGhlLXJld3JpdHRlbi1wYXRofQ=="}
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
        image: busybox:1.37.0-musl
        env:
        - {name: DONE, valueFrom: {secretKeyRef: {name: visitor, key: done}}}
        - {name: GW, value: "$GW"}
        command:
        - sh
        - -c
        - |
          get() {
            r=\$(timeout 5 wget -T 3 -qO- --header "Host: \$1" "http://\$2\$3" 2>&1) || r="error: \${r##*: }"
          }
          page() {
            get $HOST "\$GW" "\$1"
            if [ "\$r" = "\$2" ]; then ok=\$((ok+1)); else echo "  \$1  wanted '\$2', got '\$r'"; fi
          }
          same() {
            get "\$1" "\$1" "\$2"
            case "\$r" in "\$3"|*"\$3"*404*) ;; *) changed="\$changed \$1";; esac
          }
          num() { echo \$((RANDOM % 900 + 100)); }
          while true; do
            ok=0; changed=""; t=\$(num); p=\$(num); room=\$((RANDOM % 90 + 10)); f=\$((RANDOM % 9 + 1))
            echo "\$(date +%T) visiting $HOST"
            page / "welcome"
            page /mapmakers "meet the mapmakers"
            page /map "museum map"
            page /map/floor/\$f "map of floor \$f"
            page /tickets "ticket desk"
            page /tickets/\$t "ticket \$t"
            page /gallery/\$room/\$p "painting \$p in room \$room"
            if [ \$ok -eq 7 ]; then
              same tickets /desk/\$t "ticket \$t"
              same tickets /tickets/\$t "error:"
              same gallery /painting/\$p/room/\$room "painting \$p in room \$room"
              same gallery /gallery/\$room/\$p "error:"
            fi
            if [ \$ok -lt 7 ]; then echo "  \$ok of 7 pages right."
            elif [ -n "\$changed" ]; then echo "  7 of 7 pages right, but no flag: these apps don't answer as they did at the start:\$changed. Fix it with Ingress only."
            else echo "  7 of 7 pages right. \$DONE"; fi
            sleep 10
          done
        resources: {requests: {cpu: 10m, memory: 8Mi}, limits: {memory: 32Mi}}
YAML
kubectl -n "$NS" rollout status deploy/visitor --timeout=180s
echo
echo "Lab 05 is ready. There is no Ingress yet. Yours needs ingressClassName: $CLASS"
echo "and host: $HOST"
echo "Start here:"
echo "  kubectl -n $NS logs deploy/visitor -f"
