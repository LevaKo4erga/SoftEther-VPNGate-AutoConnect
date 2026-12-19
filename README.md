# SoftEther VPN Gate AutoConnect (Windows)

🌐 **Language:** **English** | [Русский](README.ru.md)

A fast, multi-threaded auto-connector and connection Watchdog for **SoftEther VPN Client** with the **VPN Gate Public VPN Relay Servers** plugin.

Instead of relying on external mirrors or APIs that may be blocked by ISPs, this tool reads the live server list directly from the running SoftEther client's memory, scans TCP ports across **64 parallel threads**, and automatically connects to the fastest working relay in your chosen country.

---

## ✨ Key Features

* **Censorship-Resilient Server Discovery:** Extracts server IPs and countries directly from the memory of the open VPN Gate plugin window via Win32 API (`ReadProcessMemory`)—no direct access to `vpngate.net` required.
* **64-Thread Port Scanner (C#):** Scans 100 candidate servers across 13 common VPN Gate ports in **2–3 seconds**.
* **Country Filtering & Memory:** Interactive country selection menu at startup with automatic exclusion of `Russian Federation` relays and persistent memory of your last choice (`last_country.txt`).
* **Smart Whitelist & Blacklist:**
  * Successful connections are cached in `good_servers.txt` for instant reconnection on future runs.
  * Unreachable or full servers are temporarily added to `bad_ips.txt` (auto-cleared every 4 hours).
* **Active Watchdog Mode:** Monitors both the SoftEther session state and real internet connectivity (`ping 1.1.1.1`) every 15 seconds. If the tunnel drops or stalls, it plays an audio alert and seamlessly switches to a new working server.

---

## 📋 Prerequisites

1. **Windows 10 / 11**.
2. **SoftEther VPN Client** with the **VPN Gate Client Plugin** installed.
3. **Administrator Privileges** (required by Windows to read process memory from `vpncmgr_x64.exe` and manage the virtual network adapter).

---

## 🚀 Installation & Usage

1. Download the repository (**Code → Download ZIP**) and extract it to a folder (e.g., `C:\VPN_Auto`).
2. Ensure the following three core files are in the same directory:
   * `MemReader.cs`
   * `AutoConnect.ps1`
   * `Start_VPN.bat`
3. Open **SoftEther VPN Client Manager**, launch the **VPN Gate Public VPN Relay Servers** plugin, and wait for the server table to load. *(If SoftEther is not running, the script will launch it automatically and prompt you to open the plugin window).*
4. Right-click **`Start_VPN.bat`** and select **Run as administrator**.
   > 💡 *Tip: Create a desktop shortcut for `Start_VPN.bat`, open **Properties → Advanced**, and check **Run as administrator** for one-click startup.*

---

## ⚙️ Configuration (`AutoConnect.ps1`)

You can customize the script behavior at the top of `AutoConnect.ps1`:

```powershell
\$AccountName = "Auto_VPNGate"                            # VPN connection profile name in SoftEther
\$SoftEtherDir = "C:\Program Files\SoftEther VPN Client"  # SoftEther installation path
\$NicName = "VPN"                                         # Virtual network adapter name
\$EnableWatchdog = \(true                                  # \)true = keep monitoring & auto-reconnect; \$false = exit after connecting
```

---

## 📂 Project Structure

* **`Start_VPN.bat`** — Entry point that launches the PowerShell script with `ExecutionPolicy Bypass`.
* **`MemReader.cs`** — C# helper module for reading server entries from process memory and performing 64-thread TCP port checks.
* **`AutoConnect.ps1`** — Core logic handling the country menu, whitelist/blacklist management, `vpncmd.exe` automation, and the Watchdog loop.
* **`last_country.txt` / `good_servers.txt` / `bad_ips.txt`** — Auto-generated local cache files (ignored by Git via `.gitignore`).

---

## ⚠️ Disclaimer

VPN Gate relay servers are operated by volunteers worldwide and maintain connection logs in accordance with the academic research policy of the University of Tsukuba. Do not use public VPN relays to transmit sensitive personal data or banking credentials.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).


Серверы сети VPN Gate поддерживаются волонтерами по всему миру и ведут журналы подключений согласно политике академического проекта Университета Цукубы. Не используйте публичные узлы для передачи конфиденциальных данных и банковских паролей.
