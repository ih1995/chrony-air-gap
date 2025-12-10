# chrony-air-gap

## Overview
The **chrony-air-gap** script automates the setup of a local NTP (Network Time Protocol) server using **Chrony** and **xinetd** on an **air-gapped Ubuntu 24.04 (Noble)** environment. This allows systems without internet access to maintain accurate system time synchronization through a local reference clock.

---

## Features
- Fully automated NTP setup using Chrony and xinetd.
- Compatible only with **Ubuntu 24.04 (Noble)** for controlled deployments.
- Configures **Chrony** as a **local stratum 10** time source.
- Provides both **NTP (port 123)** and **TIME protocol (RFC 868, port 37)** services.
- Includes privilege validation and OS detection mechanisms.
- Displays post-installation guidance and usage examples.

---

## Requirements
- **Root privileges** (the script automatically checks for this).
- Supported OS: **Ubuntu 24.04 (Noble)**.
- Internet access is only required during package installation.

---

## Installation & Usage

1. Clone project to your system:
   ```bash
   su - root
   git clone https://gitlab.homayouni.info/homayouni/chrony-air-gap
   cd chrony-air-gap
   ```
2. Run the script:
   ```bash
   bash chrony-air-gap.sh
   ```

---

## What the Script Does

### 1. Privilege and OS Validation
- Checks if the current user has root privileges.
- Detects the OS version and ensures it’s Ubuntu 24.04 (Noble).

### 2. Package Installation
Installs the required packages:
- `chrony` – the core NTP synchronization service.
- `net-tools` – for network utilities such as `netstat`.
- `xinetd` – super-server for TIME protocol services.
- `rdate` – for manual time updates.

### 3. Chrony Configuration
Backs up the existing `/etc/chrony/chrony.conf` and replaces it with a custom configuration:
```bash
confdir /etc/chrony/conf.d
sourcedir /run/chrony-dhcp
sourcedir /etc/chrony/sources.d
keyfile /etc/chrony/chrony.keys
driftfile /var/lib/chrony/chrony.drift
ntsdumpdir /var/lib/chrony
logdir /var/log/chrony
maxupdateskew 100.0
rtcsync
makestep 1 3
leapsectz right/UTC
local stratum 10
allow all
port 123
```
### 4. xinetd Configuration
The TIME protocol service configuration is stored in `/etc/xinetd.d/time`:
```bash
service time {
    disable         = no
    type            = INTERNAL
    id              = time-stream
    socket_type     = stream
    protocol        = tcp
    user            = root
    wait            = no
}

service time {
    disable         = yes
    type            = INTERNAL
    id              = time-dgram
    socket_type     = dgram
    protocol        = udp
    user            = root
    wait            = yes
}
```

---

## Service Management
### Enable Services at Boot
```bash
systemctl enable chrony xinetd
```

### Start or Stop Services
```bash
systemctl start chrony xinetd
systemctl stop chrony xinetd
```

---

## Post‑Setup Usage and Verification
After installation, the following commands can be used:

| Function | Command |
|-----------|----------|
| **Fetch server date via HTTP (requires internet)** | `curl -sI https://google.com | grep -i '^date:' | cut -d' ' -f2- | xargs -I{} date -d "{}" +%s` |
| **Set system date manually (epoch time)** | `date -s @epoch-time` |
| **Check Chrony status (offset, frequency, stratum, etc.)** | `chronyc tracking` |
| **List active NTP sources and sync status** | `chronyc sources` |
| **List all listening ports and processes** | `netstat -puntl` |

---

## Example Output
Example of expected verification with `chronyc tracking`:
```
Reference ID    : 127.127.1.1 (Source: LOCAL)
Stratum         : 10
System time     : stable
Last offset     : 0.000000 seconds
Frequency       : 0.00 ppm fast
```

---

## Backup Information
The script automatically creates backups before overwriting configuration files:
- `/etc/chrony/.chrony.conf.backup`
- `/etc/xinetd.d/.time.orig`

---

## Notes
- Designed for air‑gapped networks (no internet time servers required).
- You can manually set the initial system time using `rdate` or epoch timestamps.
- Ensure client systems (Linux/Windows) are configured to sync from this NTP server.

---

## License

The Hand Project is licensed under the GNU General Public License v3.0 (GPL‑3.0).

You are free to use, modify, and distribute this software, provided that:
- All redistributions must include the same license and attribution.
- Any derivative work must be released under GPL‑3.0 as well.
- There is no warranty; this software is provided “as is”.

For full license terms, see: [https://www.gnu.org/licenses/gpl-3.0.txt](https://www.gnu.org/licenses/gpl-3.0.txt)

---

## Author Notes
This script is part of the **Homayouni.info Infrastructure Toolkit**, a collection of deployment and observability automation utilities designed for reliability and minimal user intervention.

**Please note that this is a personal project, and before deploying it in a production environment, you should review the systemd service file and reconsider the way the Python Flask application is executed.**

---

## Credits
- **Solution design & algorithms** – *Iman Homayouni*  
- **Documentation** – *ChatGPT (OpenAI)*  
© 2025 Homayouni.info
