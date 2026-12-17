# Security lab notes

## Day 1 — Isolated lab network and Kali
- Pulled the official image kalilinux/kali-rolling
- Created the internal network seclab-net (172.30.0.0/24, --internal: no internet, nothing exposed on the host)
- Started a kali container with the kali-root volume for /root, attached to the default network (updates) and seclab-net (targets)
- Proved isolation: a test container on seclab-net reaches kali by name but cannot reach the internet

## Day 2 — Slim Kali image from a Dockerfile
- Image: seclab/kali:day2, built from ./Dockerfile
- Tools: nmap tcpdump tshark sqlmap nikto john hydra whatweb gobuster
- Problems fixed:
  - Clock was behind, so apt rejected Kali's signatures ("Not live until …"): fixed with timedatectl set-ntp true
  - The full kali-linux-headless set (with GUI extras, Apache, PHP) didn't fit the 25 GB disk: switched to a slim tool list with --no-install-recommends and enlarged the VM disk
  - docker commit was slow and needed extra space: building from a Dockerfile is repeatable and lighter
- Lesson: never remove a container before the image that replaces it exists

## Day 3 — 2026-12-15
- Lab runs from ~/seclab/docker-compose.yml: kali + juiceshop
- Juice Shop: http://juiceshop:3000 from Kali only, no host ports, internet blocked
- Routine: docker compose up -d / stop / start / exec kali bash / down
- Free disk:   23G

## Day 4 — 2026-12-17
- Added DVWA (ghcr.io/digininja/dvwa) and MariaDB 10.11 to docker-compose.yml
- dvwa on seclab-net + dvwa-backend; dvwa-db only on dvwa-backend (internal): Kali cannot reach the database
- Passwords in .env (git-ignored), template in .env.example
- Checked: no published ports on the host (docker compose ps, ss -tlnp)
- DVWA default login admin / password, security level low

## Day 5 — 2026-12-17
- Wrote RULES.md: scope (seclab-net 172.30.0.0/24, own lab, permitted platforms), out of scope, working rules, stop conditions
- Added scripts/reset.sh: resets juiceshop, dvwa and dvwa-db (erases DVWA's database), then checks targets and isolation
- Kali, kali-root and seclab-net are never touched by the reset
