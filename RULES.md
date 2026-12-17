# Rules of engagement

These rules cover everything I do in this lab. If an action isn't clearly allowed here, I don't do it.

## In scope
- The practice targets in this repository's lab, on the Docker network seclab-net (172.30.0.0/24): juiceshop and dvwa
- The kali container and my own lab VM
- Practice platforms where I have my own account and that explicitly allow testing (for example TryHackMe and Hack The Box), within their rules
- My own cloud lab accounts, within the provider's policies

## Out of scope
- Every other device or network: my home network and router, my employer's or school's systems, other people's devices
- Any host on the internet, including sites I only want to "check"
- Third-party services and APIs, even if they look vulnerable

## How I work
- Targets live only on internal networks with no published ports; I check this after every change (docker compose ps, ss -tlnp)
- I reset the targets with scripts/reset.sh instead of leaving them modified
- Captures, scan output and loot stay in ignored folders (scans/, loot/, *.pcap) and are never pushed
- No real passwords, keys or personal data in this repository; lab secrets go in .env
- If I notice a weakness in real software outside the lab, I report it privately to its owner and do not test it

## Stop conditions
I stop immediately if:
- a tool is pointed at an address outside 172.30.0.0/24 or a practice platform's assigned targets
- the isolation check fails (seclab-net reaches the internet)
- I am unsure whether something is in scope
