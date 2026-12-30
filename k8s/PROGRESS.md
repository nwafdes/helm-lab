# Progress

Updated 30 December 2026, after lab 05. Roadmap stage: **1, Networking**.

## Now

- **Open lab:** none
- **Waiting for the learner:**
  - the question from [lab 05](labs/lab-05-museum-door/brief.md): what the `tickets` Service answers for `/tickets/T` when asked directly, and what that proves
  - answers to the [Ingress questions](questions/2026-12-30-ingress-paths/questions.md)

## Next lab

**Lab 06: say what each request does, before you send it.**

| | |
|---|---|
| Topic | Ingress paths: reading the regex, its capture groups, and its effect on the whole hostname |
| Kind | Predict: you read the Ingresses and send your answers first, then run the lab and compare |
| Level | Medium |
| Leave out | NetworkPolicy, and the paths of labs 04 and 05 |
| For the agent | `next-lab.b64` holds what it must contain |

**Why:** lab 05 was solved with help on the regex, so the topic stays and the level doesn't rise. There has been no predict lab yet. It's also the kind that shows whether you can read a regex without AI. This will be the third lab in a row on Ingress paths, so lab 07 moves to another topic.

## Labs

| Lab | Made | Topic | Kind | Level | Result | Hints |
|---|---|---|---|---|---|---|
| [01 silent shop](labs/lab-01-silent-shop/brief.md) | 27 Dec 2026 | NetworkPolicy, Service, DNS | Fix | Medium | Solved with help, 28 Dec | Web search and AI |
| [02 flaky checkout](labs/lab-02-flaky-checkout/brief.md) | 28 Dec 2026 | Service endpoints, NetworkPolicy | Fix | Medium | Solved with help, 28 Dec | 2 |
| [03 half the stock](labs/lab-03-half-the-stock/brief.md) | 29 Dec 2026 | Named ports, NetworkPolicy | Fix | Medium | Solved without help, 29 Dec | None |
| [04 wrong page](labs/lab-04-wrong-page/brief.md) | 30 Dec 2026 | Ingress regex and rewrite | Fix | Hard | Solved with help, 30 Dec | 3 |
| [05 museum door](labs/lab-05-museum-door/brief.md) | 30 Dec 2026 | Ingress paths, capture groups and rewrite | Build | Medium | Solved with help, 30 Dec | AI, for the regex |

## Requests

The newest **Open** one decides the next topic.

| Date | Request | Status |
|---|---|---|
| 30 Dec | A lab around finding an app's paths, capture groups, rewrite and regex | Done: lab 05 |
| 28 Dec | Build monitoring, with an alert for a full disk. "Maybe this is too far from now" | Parked until stage 3, or until asked again |

**Always**

- Labs from Sunday to Thursday, each one based on how the last one went (27 Dec).
- In a chat, a base64 block to paste, not a file to copy (27 Dec).
- Labs that build something too, not only repairs (28 Dec).
- No lab that feels like a copy of the last one. Lab 03 did (29 Dec).
- The goal is to become an expert in Kubernetes (30 Dec).
