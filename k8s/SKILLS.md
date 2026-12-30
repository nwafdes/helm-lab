# Skills

Updated 30 December 2026. How a skill moves between lists is in [STANDARD.md](STANDARD.md), section 7. *(inferred)* means an agent worked it out, and no lab or answer has confirmed it yet.

## Good at

| Skill | Stage | Evidence |
|---|---|---|
| Services: selectors, endpoints and named ports | 1 | Lab 02, 28 Dec: had found the wrong pod behind the Service and fixed the selector before the first hint. Lab 03, 29 Dec: read `targetPort` by name, explained why it leads to two ports, and ruled the Service out |

### Probably good at

Seen in the Helm work here, *(inferred)*: nobody recorded whether there was help, and no lab has tested it.

| Skill | Stage | Evidence |
|---|---|---|
| Helm templating: helpers, `required`, own or existing Secret | 7 | Chart commits, 6 to 11 Nov; `helm/evidence/3.2` |
| Helm releases: upgrade, history, rollback | 7 | `helm/evidence/last/rollout.txt`, 12 Nov: ten revisions, four of them rollbacks |
| Umbrella charts: one subchart twice by alias, conditions | 7 | `helm/charts/tamhub-platform/Chart.yaml`, 11 and 12 Nov |
| Locked-down containers: non-root, read-only filesystem, no capabilities | 4 | `helm/evidence/3.3/secure-by-default.txt`, 9 Nov |

The learner also says they know the CKA content (27 Dec). Treat that as true when you explain, and let the labs confirm it topic by topic.

## Improving

| Skill | Stage | Evidence | What would prove it |
|---|---|---|---|
| Method: starting from the symptom, not from the whole app | All | 28 Dec, own words: takes every piece apart, "which consumes a lot of time". Lab 03, 29 Dec: went straight to the failing pod | A lab with several apps where only one hop matters |
| NetworkPolicy: allow the pod's port, not the Service's | 1 | Lab 01: missed it. Lab 03: opened the right pod port | Again, in a different setting |
| NetworkPolicy: both directions, and one gate per pod | 1 | Lab 02: thought a policy can't cause partial failures, and needed a hint. Lab 03: fixed egress and ingress | Predict which calls pass, from the policies alone |
| NetworkPolicy: rules add up, with no order | 1 | Lab 01, 28 Dec: explained it correctly, after searching the web | Same lab as above |
| Finding which paths an app serves | 1 | Lab 04, 30 Dec: "the main difficulty". Lab 05, 30 Dec: read the routes in the ConfigMaps, with no hint | Again on another day, with an app whose routes aren't in a ConfigMap |
| Ingress: what `rewrite-target` does | 1 | Lab 04: "I don't understand the concept of it". Lab 05, 30 Dec: explained that the backend sees a different path, and kept each rewrite in its own Ingress | Say what the pod receives, before sending the request |
| Growing a node's disk with LVM | 6 | 27 Dec: asked what the commands do, grew both nodes, then gave the right order for next time | Do it again without notes |

## To learn: method

These go into every lab, whatever its topic. The first row comes first.

| Skill | Evidence | Missing step |
|---|---|---|
| Knowing what a test proves *(inferred pattern)* | Lab 01: a call to the IP failed too, which ruled out DNS as the only fault, and that clue wasn't used. Lab 04: took a 404 straight from the pod to mean it wasn't an Ingress problem, though the Ingress changes the path | Reading what the test shows |
| Changing one thing at a time *(inferred)* | Lab 01: added DNS and recreated the Service, then wasn't sure which one fixed it | Testing after each change |
| Selecting output by name, not position *(inferred)* | `helm/evidence/last/env-variables.txt`, 12 Nov: a color listed as a region | Checking the proof |

## To learn: topics

In order, stage by stage.

| Skill | Stage | Evidence | Missing step |
|---|---|---|---|
| Ingress: reading and writing the regex and its capture groups | 1 | Lab 04: needed a hint on which group the rewrite uses. Lab 05, 30 Dec, own words: took the regex from AI after describing the concept | How it works |
| Ingress: `use-regex` and its effect on the whole hostname | 1 | Lab 04: two hints. Lab 05: ended `/map` correctly, but the regex came from AI, so it isn't shown yet *(inferred)* | How it works |
| DNS in the cluster: egress to it, and testing it alone | 1 | Lab 01: found with web and AI help, not tested since | Knowing it can be blocked |
| Ingress: TLS | 1 | Not tested here | Not started |
| Gateway API | 1 | Not tested here. It replaces the retired ingress-nginx | Not started |
| How a packet travels with Calico | 1 | Not tested here | Not started |
| CRDs and controllers | 2 | 27 Dec, own words: a weakness | Not started |
| Metrics and alerts | 3 | 28 Dec, own words: wants to build it, after a node ran low on disk | Not started |
| Umbrella values: they need the subchart's alias *(inferred)* | 7 | `helm/env/test-umbrella-chart.yaml`, 11 Nov: keys at the top level, where the subchart can't see them | How it works |
