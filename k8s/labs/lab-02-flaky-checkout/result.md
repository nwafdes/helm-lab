# Lab 02 result

- **Date:** 28 December 2026
- **Result:** solved with help, right flag
- **Hints:** 2. The first, to match endpoints with pods, wasn't needed: the learner had already done it. The second pointed at the pods each policy selects
- **Time:** 45 to 60 minutes

**In the learner's words:** "This is my problem, trying to deassemble every piece, even if the application is big, which consumes a lot of time." Found `audit` behind the Service and fixed the label. Ruled out a policy, because "network policy is a gate, whether it's open or closed".

**What it shows**

- Found and fixed the Service fault alone.
- Thought a policy can't cause partial failures. Explained on 28 December: each pod has its own gate.
- Named the habit to change: start from the symptom, not from the whole application.
