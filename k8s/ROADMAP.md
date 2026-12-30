# From here to expert

**Start, December 2026:** knows the CKA content, and is weak in networking and CRDs (own words, 27 Dec). Solves medium networking faults, still with some help.

**Expert means:** given a cluster and a fault never seen before, you find it from the symptom, explain it to someone else, fix it safely, and change the design so it doesn't come back.

The learner chose the start: networking, then CRDs, with monitoring as a build. The rest of the order is an agent's proposal, so change it when the learner wants to.

| Stage | Learn | Exit test, without help |
|---|---|---|
| **1. Networking** (now) | Services and EndpointSlices, DNS, NetworkPolicy, Ingress paths and TLS, Gateway API, how a packet travels with Calico | Three mixed faults in one namespace, where you name the failing hop before you change anything |
| **2. Extending Kubernetes** | CRDs with validation and versions, status and conditions, operators, finalizers, admission policies | Write a CRD that rejects bad objects, and free one stuck in deletion |
| **3. Seeing what happens** | metrics-server, Prometheus, alerts, logs, events | An alert that fires before a node's disk fills up |
| **4. Security** | RBAC, service accounts, Pod Security, Secrets, image trust, audit logs | Give a team only what it needs, and prove what it can't do |
| **5. Workloads and storage** | Requests, limits and eviction, probes, scheduling, disruption budgets, autoscaling, StatefulSets, a StorageClass | Drain the worker with no failed request, and bring back a database from its volume |
| **6. Running the cluster** | etcd backup and restore, upgrades, certificates, broken nodes and control plane | Restore the cluster from a backup, then upgrade it |
| **7. Delivery** | Chart tests, values schemas, Argo CD, progressive rollout | A change goes from git to the cluster and back, with no `kubectl apply` |
| **8. Expert** | A small controller of your own, scaling and tuning, design reviews, teaching | Two unseen faults in one hour with a written cause for each, then teach one of them back |

**Before you start a stage**

- Stage 3: metrics-server first, then a small Prometheus. Check the free memory.
- Stage 5: installing a StorageClass is the first lab.
- Stage 6: these labs can break the cluster, so take VM snapshots first. They need the learner's clear yes each time, because they can't stay in one namespace.
- Stage 8: the two-node cluster is too small for scale tests. Read and simulate instead.

From lab 10 on, every fifth lab goes back to an earlier skill, unless a request or an unfinished topic comes first. Stages 3 and 7 hold build labs, and can come sooner if the learner asks.
