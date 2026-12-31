_This project is being created as part of the 42 curriculum by viceda-s and alehenri._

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

## Deploy

You need Terraform, Ansible, an SSH key in `~/.ssh/id_ed25519` and AWS credentials in
`~/.aws/`. The order of the work is in the
[roadmap issue](https://github.com/viceda-s/cloud-1/issues/13).

```bash
terraform -chdir=terraform init
terraform -chdir=terraform apply -var servers=2   # also writes ansible/inventory.ini

cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook playbook.yml
cd ..

./check.sh <server-ip>
```

The site is at `https://<ip-with-dashes>.sslip.io`, and phpMyAdmin at the same name
with `pma.` in front.

**Destroy the servers when you finish.** They cost money or credits until you do:

```bash
terraform -chdir=terraform destroy
```

### Passwords

Each server generates its own on the first deployment. To read them:

```bash
ssh ubuntu@<server-ip> sudo cat /opt/cloud1/.env
```

The WordPress user is `webmaster`. The phpMyAdmin user is `wordpress`, with `DB_PASSWORD`.

### Your own domain

Point a name such as `example.duckdns.org` to the server, then write it in
`ansible/host_vars/<server-ip>.yml` and run the playbook again:

```yaml
wordpress_domain: example.duckdns.org
```

### Another provider, or a local virtual machine

Terraform is optional. Copy `ansible/inventory.example.ini` to `ansible/inventory.ini`
with the addresses of any Ubuntu 22.04 servers. If they have no public address, ask for
self-signed certificates:

```bash
ansible-playbook playbook.yml -e wordpress_caddy_option=local_certs
CURL_OPTS=-k ./check.sh <server-ip>
```

## AI usage

Claude Code wrote the first version of the repository setup, the Terraform and
Ansible code, the Compose file, `check.sh` and this documentation, and proposed the
design decisions listed in `docs/ARCHITECTURE.md`. The group chose the project and AWS.
After this initial setup, AI-written changes reach `main` only through a pull request
that says so and that a group member has read.
