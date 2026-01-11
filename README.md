#  Auto-Sync Interruptor (Pixel-Triggered Firewall Automation)
**Network Security | Automation | Windows API Integration**

##  Overview
This project is an advanced **AutoHotkey (AHK)** utility designed to automate Windows Defender Firewall rules based on real-time visual state detection. Originally conceptualized for managing high-latency synchronization in distributed client-server environments (specifically for "No Save" logic in gaming sessions), it utilizes pixel-color signatures to trigger network blocks via `netsh`.

##  Technical Features
- **Dynamic Firewall Orchestration**: Uses `netsh advfirewall` to inject and prune outbound rules on-the-fly.
- **Visual State Recognition**: Implements `PixelSearch` algorithms to monitor the screen for specific state-change signatures (e.g., "Transaction Complete" or "Heist Passed" screens).
- **Stiff-Window Logic**: Incorporates a "Safety Pulse" (45-second block window) to ensure transaction bypass without triggering client-side timeouts or crashes.
- **Admin-Level Execution**: Features auto-escalation to Administrator privileges to interact with system-level network filters.

##  How It Works
The script operates as a **Closed-Loop Control System**:
1. **Sensor**: The script scans the primary display for the Hex color `0xFFD700` (Gold).
2. **Controller**: Upon detection, the logic breaks the monitoring loop and sends an interrupt command.
3. **Actuator**: An outbound firewall rule is created for the target IP `192.81.241.171`.
4. **Safety Reset**: After a 45-second timer, the rule is deleted, restoring full duplex communication.



##  Code Snippet: The Trigger Mechanism
```autohotkey
ScanForStateChange:
    PixelSearch, Px, Py, 0, 0, %A_ScreenWidth%, %A_ScreenHeight%, 0xFFD700, 5, Fast RGB
    if (ErrorLevel = 0) {
        RunWait, netsh advfirewall firewall add rule name="SyncBlock" dir=out action=block remoteip="192.81.241.171",, Hide
    }
return
📂 Installation & Usage
Ensure AutoHotkey is installed.

Clone the repository and run CayoAutoGlitch.ahk as Administrator.

Hotkeys:

Ctrl + ]: Manual Override (Force Block)

Ctrl + [: Manual Restore (Force Unblock)

⚠️ Disclaimer
This tool is intended for educational purposes regarding network administration and automation. Use in online environments may violate specific Terms of Service.

Developed by: Doge/Ehabsen
