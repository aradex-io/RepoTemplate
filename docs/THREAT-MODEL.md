# Threat model

How much security work this project needs, and which. Fill in every _italic_ field, keep it to about a
page, and update it when the environment changes.

## The rule

**Security effort matches the project's threat posture and environment.** Do not spend days building
controls that suit a public application for a tool that never leaves a trusted network. Do not ship a
public application with the habits of an internal one.

| Posture | When | What to do |
|---------|------|------------|
| **A. Development** | Not in real use yet | Weight the work heavily toward functionality, efficiency and effectiveness. Write down security work the target environment will need, and give it a version. Do not build it early |
| **B. Internal, trusted** | Lives only on internal networks, with trusted users and hosts | Never over-engineer security. It must not hamper or slow the work. No hardening against trusted users, hosts or the project's own components |
| **C. Public-facing** | App stores, public websites, public APIs, anything strangers can reach | Consider the real risks in context: accounts and authorization, untrusted input, user data and privacy, secrets, dependencies, abuse, platform rules |

- A project in development that will become public works as A, and meets C before its first public release.
- One part can have its own posture, such as a public API in an internal system. List it below.
- **In every posture:** no secrets in the repository, and no careless loss of data. These are ordinary
  correctness, not extra security work.

## This project

| Field | Value |
|-------|-------|
| Posture now | _A, B or C_ |
| Posture at release | _A, B or C, and the version where it changes_ |
| Where it runs | _hosts, network, app store_ |
| Who can reach it | _users, other systems, the public_ |
| What is worth protecting | _data, credentials, money, reputation, or "nothing sensitive"_ |
| Confirmed by the owner | _date, or "not yet"_ |

### Realistic threats

Only what could plausibly happen in this environment. For B, "none beyond mistakes" is a fine answer.

| Threat | What it would cost | What we do about it |
|--------|--------------------|---------------------|
| _example_ | _example_ | _control, or "accepted"_ |

### Out of scope

What this project deliberately does not defend against, so that reviews do not raise it again.

- _example: a malicious user who already has a shell on the host_

## Using this file

- **Plans** take their security requirements from here and add no others.
- **Reviews** judge security findings against this posture. A finding that needs an attacker who is out of
  scope is not a finding.
- **Revisit** when the project becomes reachable by new people, handles new kinds of data, or moves to a
  new environment. The owner decides a change of posture.
