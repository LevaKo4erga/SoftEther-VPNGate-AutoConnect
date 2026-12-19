# SoftEther VPN Gate AutoConnect (Windows)

🌐 **Language:** **English** | [Русский](README.ru.md)

A fast, multi-threaded auto-connector, connection Watchdog, and system tray manager for **SoftEther VPN Client** with the **VPN Gate Public VPN Relay Servers** plugin.

Instead of relying on external mirrors or APIs that may be blocked by ISPs, this tool reads the live server list directly from the running SoftEther client's memory, scans TCP ports across **250 parallel async tasks**, races top candidates simultaneously, verifies real download throughput, and manages everything cleanly from the Windows system tray.

---

## ✨ Key Features

* **Censorship-Resilient Discovery & Snapshot Cache:** Extracts server IPs and countries directly from the open VPN Gate plugin window via Win32 API (`ReadProcessMemory`) and caches a 3-hour local snapshot (`servers_snapshot.json`), so it keeps working even if you close the plugin window.
* **250-Task Async Scanner & Parallel Connection Racing:** Scans 100 candidate servers in ~1 second, displays a top-10 port/latency preview, and races up to 3 top relays simultaneously (`Auto_VPNGate_1..3`), keeping the fastest winner without dropping the active tunnel.
* **Smart Port Learning & Uptime Scoring:** Tracks which ports bypass ISP filtering (`port_stats.json`) and scores relays based on real speed and continuous uptime (`server_scores.json`).
* **Real Speed & Bandwidth Watchdog:** Verifies external IP, location, and download speed (`Mbps`) upon connecting, and runs periodic background speed checks to automatically switch away from degraded relays.
* **System Tray UI, Color Status & Toast Alerts:** Minimizes cleanly to the Windows notification area with a dynamic color-coded shield icon (Yellow = scanning, Green = connected, Red = disconnected), desktop notifications, and session traffic/uptime stats.
* **DPI Evasion, Split Tunneling & Kill Switch:**
  * Masks SoftEther traffic with browser-like HTTP headers (`EnableDpiMasking`), randomizes adapter MAC addresses, and applies custom DNS (`1.1.1.1`, `9.9.9.9`).
  * Optional **Split Tunneling** routes local subnets directly through your ISP gateway while sending international traffic over VPN.
  * Optional **Kill Switch** blocks non-VPN outbound traffic via Windows Firewall during reconnections.
* **One-Click Windows Autostart (No UAC Prompt):** Toggle silent startup at Windows logon directly from the tray menu or hotkey `[A]`.

---

## 🎮 Hotkeys & Tray Controls

* **`[1]–[9]`** — Instant switch to a country from your `FavoriteCountries` list.
* **`[N]`** — Force switch to the next server immediately.
* **`[P]`** — Deep scan across **60 standard and alternative VPN ports**.
* **`[C]`** — Abort current search and return to the country selection menu.
* **`[S]`** — Show current session uptime and downloaded/uploaded traffic stats.
* **`[A]`** — Toggle silent Windows autostart (Task Scheduler with highest privileges).
* **`[R]`** — Reset blacklist, whitelist, and server scores.

---

## 🚀 Installation & Usage

1. Download **`SoftEther-VPNGate-AutoConnect-v1.1.1.zip`** from [**Releases**](../../releases/latest) and extract it to a folder (e.g., `C:\VPN_Auto`).
2. Open **SoftEther VPN Client Manager** and launch the **VPN Gate Public VPN Relay Servers** plugin so the server list loads once.
3. Right-click **`Start_VPN.bat`** and select **Run as administrator**.

---

## ⚙️ Configuration (`config.json`)

On first run, `config.json` is generated automatically:

```json
{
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
    "MinimizeToTray": true
}
```

---

## ⚠️ Disclaimer

VPN Gate relay servers are operated by volunteers worldwide and maintain connection logs in accordance with the academic research policy of the University of Tsukuba. Do not use public VPN relays to transmit sensitive personal data or banking credentials.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
