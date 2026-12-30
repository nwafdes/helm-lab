# Progress

Updated 30 December 2026, after lab 04. Roadmap stage: **1, Networking**.

## Now

- **Open lab:** none
- **Waiting for the learner:** answers to the [Ingress questions](questions/2026-12-30-ingress-paths/questions.md)

## Next lab

**Lab 05: write the Ingress rules yourself.**

| | |
|---|---|
| Topic | Ingress paths: finding what an app serves, capture groups, `rewrite-target` and `use-regex` |
| Kind | Build: the apps run, there's no Ingress yet, and a checker lists the pages that are still wrong |
| Level | Medium |
| Leave out | NetworkPolicy, and lab 04's paths |
| For the agent | `next-lab.b64` holds what it must contain |

**Why:** you asked for it on 30 December: "let's build something around these so we can get a complete understanding of it". Lab 04 was solved with help, so the topic stays and the level doesn't rise. The last two labs were fixes, so a build is due.

## Labs

| Lab | Made | Topic | Kind | Level | Result | Hints |
|---|---|---|---|---|---|---|
| [01 silent shop](labs/lab-01-silent-shop/brief.md) | 27 Dec 2026 | NetworkPolicy, Service, DNS | Fix | Medium | Solved with help, 28 Dec | Web search and AI |
| [02 flaky checkout](labs/lab-02-flaky-checkout/brief.md) | 28 Dec 2026 | Service endpoints, NetworkPolicy | Fix | Medium | Solved with help, 28 Dec | 2 |
| [03 half the stock](labs/lab-03-half-the-stock/brief.md) | 29 Dec 2026 | Named ports, NetworkPolicy | Fix | Medium | Solved without help, 29 Dec | None |
| [04 wrong page](labs/lab-04-wrong-page/brief.md) | 30 Dec 2026 | Ingress regex and rewrite | Fix | Hard | Solved with help, 30 Dec | 3 |

## Requests

The newest **Open** one decides the next topic.

| Date | Request | Status |
|---|---|---|
| 30 Dec | A lab around finding an app's paths, capture groups, rewrite and regex | Open, for lab 05 |
| 28 Dec | Build monitoring, with an alert for a full disk. "Maybe this is too far from now" | Parked until stage 3, or until asked again |

**Always**

- Labs from Sunday to Thursday, each one based on how the last one went (27 Dec).
- In a chat, a base64 block to paste, not a file to copy (27 Dec).
- Labs that build something too, not only repairs (28 Dec).
- No lab that feels like a copy of the last one. Lab 03 did (29 Dec).
- The goal is to become an expert in Kubernetes (30 Dec).
