# Cybersecurity Bash Automation Suite

A collection of four Linux Bash automation scripts developed during the Cyber Defense training program at John Bryce. These tools automate network reconnaissance, remote anonymous scanning, vulnerability assessment, and SOC attack simulations.

---

## Projects Overview

### 1. Network Discovery & Protocol Analysis (`01-Network-Discovery-Mapper`)
An automated reconnaissance script that maps local and external network configurations and pairs active discovery with passive traffic analysis:
* Extracts local IP, MAC address, hardware vendor lookup via API, default gateway, DNS, and DHCP server details.
* Identifies external public IP and ISP via WHOIS and checks connection type (Ethernet or WiFi).
* Includes passive network traffic analysis with Wireshark (ICMP, DNS, NBNS) and external footprint checks using Shodan.

### 2. Remote Anonymous Reconnaissance (`02-Remote-Anonymous-Recon`)
A multi script automation workflow for executing anonymous reconnaissance tasks on a remote Linux host:
* Verifies root privileges and automates dependency installation (`sshpass`, `nmap`, `whois`, `geoip-bin`, `perl`).
* Deploys and configures **Nipe** on a remote server over SSH/SCP to route traffic through the Tor network and verifies anonymity via GeoIP lookup.
* Executes remote `whois` and `nmap` service scans, retrieves results back to the local machine, cleans up remote artifacts, and generates a timestamped `audit_log.log`.

### 3. Automated Vulnerability & Password Scanner (`03-Automated-Vulnerability-Scanner`)
An interactive penetration testing and vulnerability assessment tool with **Basic** and **Full** scanning modes:
* **Basic Scan:** Runs TCP/UDP port discovery with `nmap` and performs automated weak password auditing against SSH, FTP, Telnet, and RDP using `hydra` with built in SecLists or custom wordlists.
* **Full Scan:** Leverages Nmap Scripting Engine (NSE) for CVE detection, integrates `searchsploit` to query matching public exploits, allows keyword filtering across scan outputs, and archives all reports into a ZIP package.

### 4. SOC Attack & Detection Simulator (`04-SOC-Attack-Simulator`)
A controlled attack simulation utility designed to test SOC alerting, log ingestion, and incident detection workflows:
* Supports targeted or randomized execution of **ARP Spoofing**, **SSH Brute Force** (Hydra), and **ICMP DoS** (`hping3`) simulations.
* Automatically fetches required wordlists if missing, restores ARP tables after spoofing tests, and logs all activity with timestamps to `/var/log/soc_attack.log` for SIEM correlation.

---

## Tech Stack & Tools
* **Languages:** Bash (Linux Shell Scripting)
* **Security & Network Tools:** Nmap (NSE), Hydra, Searchsploit, Wireshark, Nipe (Tor), hping3, WHOIS, SSH/SCP

> **Disclaimer:** All scripts and simulations were built and tested strictly in isolated virtual lab environments for educational and defensive security purposes.
