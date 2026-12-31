# Architecture

## From nothing to a working site

```mermaid
flowchart LR
    T[Terraform] -->|creates| S[Ubuntu 22.04 servers]
    T -->|writes| I[inventory.ini]
    I --> A[Ansible]
    A -->|firewall, docker, wordpress roles| S
```

Terraform only creates machines. Ansible needs nothing but SSH and Python, so it also
works on a server that Terraform did not create, which is what the subject asks for.

## Inside a server

```mermaid
flowchart LR
    V([Visitor]) -->|80, 443| C[Caddy]
    subgraph front
        C -->|domain| W[WordPress]
        C -->|pma.domain| P[phpMyAdmin]
    end
    subgraph back [back: no internet access]
        W --> D[(MariaDB)]
        P --> D
    end
```

Caddy is the only container with published ports. It picks the site from the host name
in the URL, redirects HTTP to HTTPS and obtains the certificates.

## Decisions

| Decision | Why |
|---|---|
| Official Docker images | The subject allows them, and it forbids redeploying the Inception images as they are |
| Caddy instead of nginx | It obtains and renews TLS certificates by itself; nginx needs a second tool for that |
| Two firewalls, AWS and `ufw` | The AWS rules do not exist on another provider, and the script must work on any server |
| No published port on the database | Docker bypasses `ufw` for published ports, so not publishing is what protects it |
| Passwords generated on the server, once | Nothing secret in the repository or on a laptop, and each server has its own |
| Named volumes | Containers can be recreated and the server rebooted without losing the database or the uploads |
| `sslip.io` names by default | A new server gets a working host name, and therefore HTTPS, without DNS setup |
| `t3.small` | The stack uses about 450 MB at rest, so 1 GB would leave little room for traffic and image uploads. AWS lists it as free tier eligible |
| Apache images for WordPress and phpMyAdmin | One service per container. The several `apache2` processes inside are workers of that one service |
| `wpcli` container that runs once | It completes the WordPress installation, so nobody has to go through the setup wizard |

## Terminology

The defence expects each member to explain these. Fill them in, in your own words, as
the matching part is reviewed.

- **Idempotent** —
- **Ansible role, handler, inventory** —
- **Terraform state** —
- **Security group** —
- **Reverse proxy** —
- **ACME challenge** —
- **Volume versus bind mount** —
- **Internal Docker network** —
