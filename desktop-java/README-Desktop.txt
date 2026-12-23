LINKCTRL Desktop (Windows / Linux / macOS)
=========================================

This is the LINKCTRL desktop companion app (local network mode).
It works on Windows, Linux, and macOS as long as Java 8+ is installed.

Requirements
- Java 8 or newer installed (https://adoptium.net)

How to run
- Windows: double-click run-linkctrl-windows.bat (or run: java -jar LINKCTRL-Desktop.jar)
- Linux: run ./run-linkctrl-linux.sh (or: java -jar LINKCTRL-Desktop.jar)
- macOS: double-click run-linkctrl-mac.command (or: java -jar LINKCTRL-Desktop.jar)

Notes
- Local mode: keep devices on the same Wi-Fi/LAN.
- Allow firewall prompts for Java on first run (TCP 17831, UDP 17830).
- Features included: local device discovery, pairing approval, connection notifications, chat/remote text channel, and owner Kick Stranger/Disconnect.
- This desktop build is a local control companion. Full screen-mirroring desktop agent requires platform-specific capture/input modules.
