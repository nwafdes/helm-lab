# Lab 05: the museum door

A museum runs four small apps: `site`, `map`, `tickets` and `gallery`. Each has a Deployment and a Service on port 80, and all of them are healthy. Nobody can reach them from outside, because there is no Ingress. You write it.

These are the public addresses, on the hostname `museum.lab-05.internal`. The letters stand for numbers that change on every visit.

| Public path | What the visitor must see |
|---|---|
| `/` | `welcome` |
| `/mapmakers` | `meet the mapmakers` |
| `/map` | `museum map` |
| `/map/floor/F` | `map of floor F` |
| `/tickets` | `ticket desk` |
| `/tickets/T` | `ticket T` |
| `/gallery/R/P` | `painting P in room R` |

The apps weren't written with these addresses in mind. Finding out which paths each app really serves is part of the lab.

**Goal:** all seven pages are right, and `visitor` prints the flag in its log. Until then the log lists what is still wrong.

```bash
bash k8s/labs/lab-05-museum-door/setup.sh
kubectl -n lab-05 logs deploy/visitor -f
```

**Rules**

- Create Ingress objects only, as many as you like. Leave the apps, their Services and `visitor` as they are.
- Add one thing at a time, and read the log after each. Note any page that was right and then stops being right.

**One question to answer at the end:** when `/tickets/T` is right through the Ingress, ask the `tickets` Service for that same path directly, from inside the cluster. What do you get, and what does that prove about the Ingress and about the app?

**Send back:** the flag or what stopped you, your answer to the question, what wasn't straightforward, whether you needed help (web and other AI count), and about how long it took.
