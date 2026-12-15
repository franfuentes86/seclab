FROM kalilinux/kali-rolling
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get -y install --no-install-recommends \
    ca-certificates curl wget bind9-dnsutils iproute2 iputils-ping netcat-traditional \
    nmap tcpdump tshark sqlmap nikto john hydra whatweb gobuster \
 && apt-get clean && rm -rf /var/lib/apt/lists/*
WORKDIR /root
