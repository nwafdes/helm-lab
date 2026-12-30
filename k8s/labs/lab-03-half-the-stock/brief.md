# Lab 03: half the stock

`orders` calls `http://inventory` 12 times in a row, and only some calls go through. Every pod is Running and Ready.

**Goal:** all 12 go through, and `orders` prints the flag in its log.

```bash
bash k8s/labs/lab-03-half-the-stock/setup.sh
kubectl -n lab-03 logs deploy/orders -f
```

**Rules**

- Keep `default-deny` and both versions of `inventory`.
- Don't edit the Deployments.
- `orders` must not reach the admin port.

**Send back:** the flag or what stopped you, whether you needed help, and about how long it took.
