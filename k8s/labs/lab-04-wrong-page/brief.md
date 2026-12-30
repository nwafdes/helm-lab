# Lab 04: the wrong page

`shopper` visits six pages on one hostname, and three come back wrong. Every pod is Running. There is no NetworkPolicy in this lab.

**Goal:** all six pages are right, and `shopper` prints the flag in its log.

```bash
bash k8s/labs/lab-04-wrong-page/setup.sh
kubectl -n lab-04 logs deploy/shopper -f
```

**Rules**

- Change only the two Ingresses, and keep both.

**Send back:** the flag or what stopped you, whether you needed help, and about how long it took.
