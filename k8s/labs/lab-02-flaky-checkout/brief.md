# Lab 02: the flaky checkout

`checkout` sends 12 payments a round to `http://payments`, and only some go through. All the pods are Running.

**Goal:** all 12 go through, and `checkout` prints the flag in its log.

```bash
bash k8s/labs/lab-02-flaky-checkout/setup.sh
kubectl -n lab-02 logs deploy/checkout -f
```

**Rules**

- Keep `default-deny`.
- Both versions of `payments` must keep serving.
- `checkout` must not reach `audit`.

**Send back:** the flag or what stopped you, whether you needed help, and about how long it took.
