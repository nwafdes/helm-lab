# Lab 01 result

- **Date:** made 27 December 2026, solved 28 December
- **Result:** solved with help, right flag
- **Help:** web search and an AI answer, which pointed to DNS
- **Time:** not given. "Too much time"

**In the learner's words:** checked the endpoints and found two pods, so called the Service accurate. Learned that policies add up and have no priority. Added DNS, "found it didn't work", deleted the Service and exposed it again, "and it worked". Not sure which of the two fixed it. A curl to the IP from inside the pod had failed too.

**What it shows**

- Reads Services and endpoints well.
- Didn't know that the policy has to allow the pod's port, not the Service's. Explained on 28 December.
- The failed call to the IP was the best clue: an IP needs no DNS, so something else was blocking too. It wasn't used *(inferred)*.
- Two changes at once left the cause unclear. Recreating the Service couldn't fix this fault, so a policy probably changed as well *(inferred, the final policies were never seen)*.
