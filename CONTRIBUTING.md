# Contributing to Cloud-1

This project is graded on a server that deploys itself in front of an evaluator, and
on both members being able to explain why it works. The workflow below protects both.

## Ground rules from the subject

These are not conventions we chose. Breaking one costs the project.

- The target is a fresh **Ubuntu 22.04** server with only SSH and Python installed.
- Only ports **22, 80 and 443** are reachable from outside.
- **One process per container**, described in a `docker-compose.yml`.
- The Ansible code is split into **roles** and is **idempotent**: a second run changes nothing.
- **No secret in the code**, not even a temporary one.
- We pay for what we forget. Run `terraform destroy` when a test is over.
- At the defence, the student logs in to the provider **as root, with their own email
  or login**. Otherwise it is treated as cheating and the defence stops.

## Branches

`main` is protected. Nothing lands on it directly. One branch per issue:

```
feat/issue-<number>-<short-slug>     new capability
fix/issue-<number>-<short-slug>      something broken
docs/issue-<number>-<short-slug>     documentation only
chore/<short-slug>                   tooling, CI, repository plumbing
```

A branch may close several issues when they can only be tested together.

## Commits

[Conventional Commits](https://www.conventionalcommits.org/), scoped by area:

```
feat(ansible): add the firewall role
fix(terraform): keep the server when a new Ubuntu image is published
docs(readme): explain how to destroy the servers
chore(ci): add the repository guard workflow
```

## Evidence

A pull request without evidence cannot be reviewed. Paste the real output:

| Change | Evidence |
|---|---|
| `terraform/` | `terraform plan`, or the summary of `terraform apply` |
| `ansible/` | The `PLAY RECAP` of two runs in a row. The second must show `changed=0` |
| Anything on the server | `./check.sh <server-ip>` |

Remove addresses and identifiers you do not want public before pasting.

## AI

The subject allows AI and fails students who cannot explain what it produced. So:

- Say in the pull request what was generated.
- The reviewer asks about anything unclear, and the author answers without the tool.
- If neither member can explain a line, it does not get merged.

## Review

One approval from the other member, all threads resolved, then merge.
