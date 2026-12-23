# Security policy

## Report in private

Open the **Security** tab of this repository and choose **Report a vulnerability**. Only the owner sees the report.
Please do not open a public issue for it.

Say what you found, in which file, and how to reproduce it. A planted fault that the gate misses is the best form.

## What counts

This repository is a guide and a starter kit that readers copy. A vulnerability here is anything that would make
their copy less safe than the guide says:

- a workflow of the kit that can publish, release or write without the approval it claims to need
- a way for text from outside (an issue, a pull request, a web page) to run as a command in a workflow or a script
- a secret, or a way to reach one, in the repository or in what it publishes
- advice in the guide that leads to an unsafe setup when a reader follows it as written

## What does not

- **A way past the agent guard** (`.claude/hooks/guard.sh`). It is a guard against mistakes, not a security
  boundary, and the guide says so. Open a public issue: every such way becomes a planted fault.
- **A check of the gate that a fault gets past** without any of the effects above. Open a public issue, for the same
  reason.
- **The sample code** in `src/records`. It stands in for your code and is not meant to be deployed.

## What you can expect

One person maintains this repository, so expect an answer within days, not hours. If the report is confirmed: a fix, a planted fault that would have caught it, a release
whose notes name the fix, and credit to you if you want it. If it is not a vulnerability, an answer that says why,
and with your consent a public issue.

The version that is supported is the latest release.
