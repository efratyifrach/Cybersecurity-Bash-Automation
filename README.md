# Cybersecurity Bash Automation Suite

A collection of four Linux Bash automation scripts developed during the Cyber Defense training program at John Bryce. These tools automate remote anonymous reconnaissance, vulnerability assessment, digital memory forensics, and SOC attack simulations.

---

## Projects Overview

### 1. Remote Anonymous Reconnaissance (`01-Remote-Anonymous-Recon`)
A multi script automation workflow for executing anonymous reconnaissance tasks on a remote Linux host:
* Verifies root privileges and automates dependency installation (`sshpass`, `nmap`, `whois`, `geoip-bin`, `perl`).
* Deploys and configures **Nipe** on a remote server over SSH/SCP to route traffic through the Tor network and verifies anonymity via GeoIP lookup.
* Executes remote `whois` and `nmap` service scans, retrieves results back to the local machine, cleans up remote artifacts, and generates a timestamped `audit_log.log`.

### 2. Automated Vulnerability & Password Scanner (`02-Automated-Vulnerability-Scanner`)
An interactive penetration testing and vulnerability assessment tool with **Basic** and **Full** scanning modes:
* **Basic Scan:** Runs TCP/UDP port discovery with `nmap` and performs automated weak password auditing against SSH, FTP, Telnet, and RDP using `hydra` with built in SecLists or custom wordlists.
* **Full Scan:** Leverages Nmap Scripting Engine (NSE) for CVE detection, integrates `searchsploit` to query matching public exploits, allows keyword filtering across scan outputs, and archives all reports into a ZIP package.

### 3. Windows Memory Forensics & Artifact Carver (`03-Windows-Memory-Forensics`)
An automated incident response and digital forensics pipeline for analyzing memory dumps and disk images:
* Automates installation and execution of file carvers (`binwalk`, `bulk_extractor`, `foremost`) to extract embedded executables, URLs, credentials, and PCAP network captures.
* Integrates **Volatility** to identify OS profiles, dump running processes (`pslist`), scan network connections (`connscan`), extract registry hives, and recover SAM usernames and startup persistence keys.
* Generates a structured investigation summary (`report.txt`) with start and end timestamps and packages all forensic artifacts into `project.zip`.

### 4. SOC Attack & Detection Simulator (`04-SOC-Attack-Simulator`)
A controlled attack simulation utility designed to test SOC alerting, log ingestion, and incident detection workflows:
* Automatically discovers active local hosts via `nmap` ping sweep and supports targeted or randomized execution of **ARP Spoofing** (`arpspoof`), **SSH Brute Force** (`hydra`), and **ICMP DoS** (`hping3`) simulations.
* Fetches required wordlists automatically if missing and logs all activity with timestamps to `/var/log/soc_attack.log` for SIEM correlation.

---

## Tech Stack & Tools
* **Languages:** Bash (Linux Shell Scripting)
* **Offensive & Network Tools:** Nmap (NSE), Hydra, Searchsploit, Nipe (Tor), arpspoof, hping3, WHOIS, SSH/SCP
* **Digital Forensics:** Volatility, Binwalk, Bulk Extractor, Foremost, Strings

> **Disclaimer:** All scripts and simulations were built and tested strictly in isolated virtual lab environments for educational and defensive security purposes.
