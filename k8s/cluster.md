# The home cluster

From the learner's own output, 27 December 2026. Ask for fresh output if a lab depends on something here. No addresses in this file, because the repo is public.

| | |
|---|---|
| Built with | kubeadm, v1.35.7, one control plane and one worker |
| Size | 2 CPU and about 3 GiB of memory per node. Lab pods run only on the worker |
| Disk | About 18 GB per node after growing it on 27 December. Keep images few and small |
| Network | Calico by the Tigera operator. NetworkPolicies are enforced |
| Service routing | No kube-proxy was found, so probably Calico's eBPF mode *(inferred)*. Don't build labs on kube-proxy or iptables |
| Ingress | ingress-nginx 1.15.1 (chart 4.15.1), class `nginx`, on NodePorts |
| Helm | v3.22.1 |
| Missing | StorageClass, and the Metrics API, so no volumes, `kubectl top` or HPA yet |

**Leave alone:** everything not labelled `home-lab-exercise=true`. That includes `default`, `frontend`, `tamhub-dev`, `tamhub-platform`, `ingress-nginx`, `calico-system`, `tigera-operator` and `kube-system`.

**Worth knowing**

- ingress-nginx was retired in March 2026 and gets no more security fixes. It's fine for learning at home, and it's why Gateway API is on the roadmap. ([Kubernetes blog](https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/))
- `kubectl get endpoints` is deprecated since v1.33. Teach `kubectl get endpointslices`.
