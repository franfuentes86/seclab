# Security Lab: Docker + Kali Linux

A self-contained, isolated security practice lab built with Docker. It is part of a 60-day daily lab plan alongside my Cloud Engineer study path (Linux servers, networking, Docker, AWS, Azure, Kubernetes, IaC).

Everything runs in containers on a private Docker network that has **no internet access and no ports published to the host**, so practice targets can only be reached from the Kali container inside the lab.

## Architecture

```
            internet (updates only)
                    │
          ┌─────────┴─────────┐
          │  Docker default   │
          │     network       │
          └─────────┬─────────┘
                    │
              ┌─────┴─────┐
              │   kali    │  seclab/kali:day2 (built from ./Dockerfile)
              └─────┬─────┘
                    │
   ┌────────────────┴────────────────┐
   │  seclab-net  172.30.0.0/24      │  --internal: no internet, no host ports
   │                                 │
   │   ┌────────────┐                │
   │   │ juiceshop  │ :3000          │  OWASP Juice Shop (practice target)
   │   └────────────┘                │
   └─────────────────────────────────┘
```

| Component | Purpose |
|---|---|
| `kali` | Attacker/analyst workstation. On the default network for package updates and on `seclab-net` to reach targets. |
| `juiceshop` | [OWASP Juice Shop](https://owasp.org/www-project-juice-shop/), a deliberately vulnerable web app for legal practice. Only on `seclab-net`. |
| `seclab-net` | Internal Docker network created with `--internal`, so targets can never reach or be reached from the internet. |
| `kali-root` | Named volume that keeps `/root` in Kali across container rebuilds. |

## Tools in the Kali image

A slim image (`--no-install-recommends`) with only the command-line tools the lab uses:

- **Recon and scanning:** nmap, whatweb, gobuster
- **Traffic capture:** tcpdump, tshark
- **Web testing:** sqlmap, nikto
- **Passwords:** john, hydra
- **Basics:** curl, wget, dig, ping, netcat, iproute2

Need another tool? Add it to the package list in the `Dockerfile` and rebuild.

## Requirements

- Linux host (or WSL2 / Docker Desktop) with Docker Engine and the Compose v2 plugin
- About 5 GB free disk to build; 40–60 GB total recommended for the full 60-day lab
- A correct system clock (`timedatectl set-ntp true`), or Kali's package signatures fail to verify

## Setup

```bash
git clone https://github.com/franfuentes86/seclab.git
cd seclab

# One time: the isolated network and the volume for Kali's home folder
docker network create --internal --subnet 172.30.0.0/24 seclab-net
docker volume create kali-root

# Build the Kali image and start the lab
docker compose up -d --build
docker compose ps
```

## Verify the lab

```bash
# Juice Shop answers from Kali (expect 200; wait ~30 s after start)
docker exec kali curl -s -o /dev/null -w '%{http_code}\n' http://juiceshop:3000

# Juice Shop is only on seclab-net and publishes no ports (second command prints nothing)
docker inspect juiceshop --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}'
docker port juiceshop

# Nothing on seclab-net reaches the internet (expect "blocked: good")
docker run --rm --network seclab-net alpine wget -q -T 5 -O- http://example.com >/dev/null \
  && echo 'NOT isolated' || echo 'blocked: good'
```

## Daily routine

```bash
docker compose up -d           # start the lab
docker compose exec kali bash  # work inside Kali
docker compose stop            # pause at the end of the day
docker compose down            # remove containers (image, volume and network are kept)
```

## Rules of engagement

Full rules: [RULES.md](RULES.md). Reset the targets to a clean state with `./scripts/reset.sh`.

- Only test containers in this lab or platforms that explicitly allow it (e.g. TryHackMe, Hack The Box).
- Never point these tools at systems you don't own or have written permission to test.
- Keep credentials, captures and scan output out of Git (see `.gitignore`).

## Progress

Day-by-day notes are in [NOTES.md](NOTES.md).

| Day | Topic |
|---|---|
| 1 | Isolated lab network and Kali container |
| 2 | Slim Kali image built from a Dockerfile |
| 3 | Kali + OWASP Juice Shop with Docker Compose |
| 4 | DVWA + MariaDB on a private back-end network |
| 5 | Rules of engagement and a reset script |
