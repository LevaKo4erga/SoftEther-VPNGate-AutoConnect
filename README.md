# SoftEther VPN Gate AutoConnect (Windows)

🌐 **Language:** **English** | [Русский](README.ru.md)

A fast, multi-threaded auto-connector, connection Watchdog, GUI settings manager, and system tray controller for **SoftEther VPN Client** with the **VPN Gate Public VPN Relay Servers** plugin.

It reads live relay servers directly from SoftEther's memory (with automatic mirror fallback when the plugin window is closed), scans TCP ports across **250 parallel async tasks**, races top candidates simultaneously, verifies real IP change and download throughput, and manages everything cleanly from the Windows system tray.

---

## ✨ Key Features

* **Bilingual Interface (`EN` / `RU`) & GUI Settings Window:** Automatically detects Windows display language (or lets you switch between `Auto`, `English`, and `Русский` in the built-in Windows Forms settings GUI from the tray menu).
* **Hybrid Server Discovery (Memory + Snapshot + Mirrors):** Extracts server IPs and countries directly from the VPN Gate plugin via Win32 API (`ReadProcessMemory`), caches a 3-hour local snapshot (`servers_snapshot.json`), and automatically fetches fresh lists from backup mirrors in the background even if the plugin window is closed.
* **250-Task Async Scanner & Parallel Connection Racing:** Scans 100 candidate servers in ~1 second, displays a top-10 port/latency preview, and races up to 3 top relays simultaneously (`Auto_VPNGate_1..3`), keeping the fastest verified winner.
* **Smart Port Learning & Uptime Scoring:** Tracks which ports bypass ISP filtering (`port_stats.json`) and scores relays based on real speed and continuous uptime (`server_scores.json`).
* **Real IP Verification & Bandwidth Watchdog:** Confirms your external IP actually changed (anti-bypass check), measures real download throughput (`Mbps`), and runs periodic background speed checks to automatically switch away from degraded relays.
* **Smart Split Tunneling (Domains & Subnets):** Route selected websites (`bypass_domains.txt`, editable right in the GUI) and custom CIDR subnets (`bypass_routes.txt`) directly through your ISP gateway while sending all other traffic through the VPN.
* **DNS Leak Prevention, DPI Evasion & Kill Switch:**
  * Sets VPN interface metric to `1` (`InterfaceMetric = 1`) and applies custom DNS (`1.1.1.1`, `9.9.9.9`) to prevent Windows DNS leaks.
  * Masks SoftEther traffic with browser-like HTTP headers (`EnableDpiMasking`) and randomizes adapter MAC addresses.
  * Optional **Kill Switch** blocks non-VPN outbound traffic via Windows Firewall during drops (while automatically unblocking mirror sync and cleaning up stale rules on startup).
* **System Tray UI, Live Stats & One-Click Autostart:** Dynamic color-coded shield icon (Yellow = scanning, Green = connected with country/IP/speed tooltip, Red = disconnected or paused), built-in Help guide (`[H]`), instant Pause/Stop (`[X]`), real tunnel traffic stats (`[S]`), and silent UAC-free Windows autostart (`[A]`).

---

## 🎮 Hotkeys & Tray Controls

* **`[1]–[9]`** — Instant switch to a country from your `FavoriteCountries` list.
* **`[N]`** — Force switch to the next server immediately.
* **`[P]`** — Deep scan across **60 standard and alternative VPN ports**.
* **`[C]`** — Abort current search and return to the country selection menu.
* **`[X]`** — **Stop / Pause** active VPN tunnel and server search (press again to resume).
* **`[S]`** — Show current session uptime and real downloaded/uploaded tunnel traffic stats.
* **`[A]`** — Toggle silent Windows autostart (Task Scheduler with highest privileges, no UAC).
* **`[R]`** — Reset blacklist, whitelist, and server scores.
* **`[H]`** — Open the built-in **Help & Hotkeys** window.

---

## 🚀 Installation & Usage

1. Download **`SoftEther-VPNGate-AutoConnect-v1.1.2.zip`** from [**Releases**](../../releases/latest) and extract it to a folder (e.g., `C:\VPN_Auto`).
2. Right-click **`Start_VPN.bat`** and select **Run as administrator**. *(Note: Opening the VPN Gate plugin window once in SoftEther Client Manager is recommended for the fastest initial discovery, or keep `EnableMirrorFallback` enabled for automatic background fetching).*
3. Right-click the shield icon in the Windows system tray to open **Settings (GUI)**, **Help**, **Session Statistics**, or switch countries.

> **Note on Windows Defender / SmartScreen:** Because this tool compiles `MemReader.cs` on the fly, reads `vpncmgr.exe` memory, and manages firewall/routing rules for Kill Switch and Split Tunneling, Windows Defender may flag it. All source code is plain-text and fully auditable; add the folder to Defender exclusions if needed.

---

## ⚙️ Configuration (`config.json`)

On first run, `config.json` is generated automatically (and can be edited via the tray **Settings (GUI)** window):

```json
{
    "Language": "Auto",
    "AccountName": "Auto_VPNGate",
    "SoftEtherDir": "C:\\Program Files\\SoftEther VPN Client",
    "NicName": "VPN",
    "EnableWatchdog": true,
    "WatchdogInterval": 15,
    "SpeedCheckIntervalMin": 10,
    "MinSpeedMbps": 0.5,
    "ScanTimeoutMs": 450,
    "EnableSoundAlerts": true,
    "EnableTlsFilter": false,
    "EnableDpiMasking": true,
    "RaceConcurrency": 3,
    "RandomizeMac": true,
    "CustomDns": ["1.1.1.1", "9.9.9.9"],
    "FavoriteCountries": ["Japan", "Netherlands", "Germany", "Korea Republic of"],
    "EnableKillSwitch": false,
    "EnableSplitTunneling": false,
    "EnableMirrorFallback": true,
    "MinimizeToTray": true
}
```

### Additional Configuration Files
* **`bypass_domains.txt`** — List of domains (one per line) routed directly through your ISP gateway when Split Tunneling is enabled (editable via GUI).
* **`bypass_routes.txt`** — Optional list of custom IPv4 subnets in CIDR notation (e.g., `192.168.100.0/24`) to bypass the VPN.

---

## ⚠️ Disclaimer

VPN Gate relay servers are operated by volunteers worldwide and maintain connection logs in accordance with the academic research policy of the University of Tsukuba. Do not use public VPN relays to transmit sensitive personal data or banking credentials.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
