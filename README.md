_This project is being created as part of the 42 curriculum by viceda-s and alex-henriques._

# Cloud-1

Automated deployment of a WordPress site on cloud servers: Terraform creates the
servers on AWS, Ansible installs everything on them, and each service runs in its
own container.

It takes over where Inception stopped. Inception runs on one virtual machine that
you prepare by hand; here, one command turns any fresh Ubuntu 22.04 server into the
same working site, on several servers at once.

## Repository map

| Path | Contents |
|---|---|
| `terraform/` | The AWS servers, their firewall rules and the SSH key |
| `ansible/` | The playbook and its roles: `firewall`, `docker`, `wordpress` |
| `check.sh` | Checks a deployed server from the outside |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | How the parts fit together, and why each choice was made |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Workflow, commit convention, and the evidence a pull request must carry |

## Status

The code arrives through pull requests; the order of the work is in the
[roadmap issue](https://github.com/viceda-s/cloud-1/issues).

## AI usage

Claude Code wrote the first version of the repository setup, the Terraform and
Ansible code, the Compose file, `check.sh` and this documentation, and proposed the
design decisions listed in `docs/ARCHITECTURE.md`. The group chose the project and AWS.
After this initial setup, AI-written changes reach `main` only through a pull request
that says so and that a group member has read.
