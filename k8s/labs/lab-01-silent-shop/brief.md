# Lab 01: the silent shop

`web` logs errors every time it calls `http://orders`. All the pods are Running.

**Goal:** `web` reaches `orders` and prints the flag in its log.

```bash
bash k8s/labs/lab-01-silent-shop/setup.sh
kubectl -n lab-01 logs deploy/web -f
```

**Rules**

- Keep the `default-deny` policy.
- `web` must still not reach `reports`. The log says so if it can.
- Don't read the script or the Secrets for answers.

**Send back:** the flag or what stopped you, whether you needed help, and about how long it took.
