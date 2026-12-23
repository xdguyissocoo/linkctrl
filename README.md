# LINKCTRL

LINKCTRL is a cross-platform remote-control project (Android + Windows/Linux/macOS desktop companion) with a premium dark cybersecurity UI and local-network (same Wi-Fi/LAN) mode.

## Download (APK + PC versions)

**Releases (download here):** https://github.com/xdguyissocoo/linkctrl/releases/latest

Release assets:
- `LINKCTRL-Android.apk` (Android)
- `LINKCTRL-Windows.zip` (Windows)
- `LINKCTRL-Linux.zip` (Linux)
- `LINKCTRL-macOS.zip` (macOS)

---

## Android Installation Guide (APK)

1. Go to the Releases page: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download **`LINKCTRL-Android.apk`**
3. Open the APK on your Android device and install it
4. If Android blocks it, allow **Install unknown apps** for your browser/file manager

**Notes:**
- If an older LINKCTRL version is installed, uninstall it first then install the latest APK.
- This APK build targets Android 5.0+ (API 21+).

---

## PC Installation Guide (Windows / Linux / macOS)

The desktop version is a Java app (works on all OSes).  
**Requirement:** Java 8+ installed (recommended: https://adoptium.net)

### Windows
#### Option A (Recommended): Git clone + click-to-run (no terminal needed after clone)
```bash
git clone https://github.com/xdguyissocoo/linkctrl.git
```
Then open the `linkctrl` folder and double-click **`LINKCTRL-Desktop.bat`**.

#### Option B: Download ZIP
1. Open Releases: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download `LINKCTRL-Windows.zip`
3. Extract it
4. Double-click `run-linkctrl-windows.bat`

### Linux (git clone + clickable app launcher)
#### Option A (Recommended): Git clone + click-to-run
```bash
git clone https://github.com/xdguyissocoo/linkctrl.git
cd linkctrl
chmod +x LINKCTRL-Desktop.sh
```
Then in your file manager open the `linkctrl` folder and double-click **`LINKCTRL-Desktop.sh`** (choose "Run" if prompted).  
(You can also run it from terminal with `./LINKCTRL-Desktop.sh`.)

#### Option B: Download ZIP
1. Open Releases: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download `LINKCTRL-Linux.zip`
3. Extract it
4. Run `./run-linkctrl-linux.sh`

If Java is missing (Ubuntu/Debian):
```bash
sudo apt update
sudo apt install -y openjdk-17-jre
```

### macOS
#### Option A (Recommended): Git clone + click-to-run
```bash
git clone https://github.com/xdguyissocoo/linkctrl.git
cd linkctrl
chmod +x LINKCTRL-Desktop.command
```
Then double-click **`LINKCTRL-Desktop.command`** in Finder.

#### Option B: Download ZIP
1. Open Releases: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download `LINKCTRL-macOS.zip`
3. Extract it
4. Run `run-linkctrl-mac.command`

### How to share/control PC screen from phone (in-app)
1. Start LINKCTRL Desktop on your PC (double-click the launcher).
2. On the PC app, copy the **Phone control link** shown at the top (includes token).
3. Make sure phone and PC are on the **same Wi-Fi/LAN**.
4. On Android, open LINKCTRL → **Remote Session** → paste the PC link.
5. Choose a mode:
   - **Open Screen** = live PC screen view + tap/drag control (full-screen button available)
   - **Mouse Mode** = turns your phone into a full-screen touchpad/virtual mouse (drag to move, tap to click, left/right/double/scroll)
   - **Keyboard Mode** = full-screen virtual keyboard / quick keys (type and send text/keys to PC)

These modes open inside the LINKCTRL Android app (in-app WebView).

### PC Notes (all OS)
- Use **Local Mode** (same Wi-Fi/LAN) for both devices.
- Allow firewall prompts on first run (UDP `17830`, TCP `17831`, TCP `17832` for screen share).
- If a stranger connects, use **Kick Stranger / Disconnect**.
- macOS may require Accessibility + Screen Recording permissions for Java to control/view screen.
- Some Linux Wayland sessions may limit screenshot/input automation (X11 works best).

---

## Features Included in Current Builds

### Android native APK (`native-android/`)
- Dark cybersecurity UI (purple/blue accents)
- Screens: Dashboard, Pair Device, Connected Devices, Remote Session, File Transfer, Settings, Security & Permissions
- **Local mode only (same network/LAN checks)**
- 6-digit pairing code + incoming connection approval
- **Device connected notifications** (system notification + in-app alerts)
- **Kick Stranger / Disconnect** owner control
- Local session/control channel (chat/text/tap/back/home) + file-offer metadata

### Desktop companion (Windows/Linux/macOS)
- Local network device discovery
- Pair request/approval flow
- Connection notifications
- Chat / remote text channel
- **Kick Stranger / Disconnect**

> Note: The desktop package is a Java cross-platform companion for local pairing/control. Full screen-mirroring desktop agent requires platform-specific capture/input modules.

---

## Repo Contents

- `native-android/` - Native Android Java source (buildable with `aapt2/javac/d8/apksigner`)
- `desktop-java/` - Desktop Java source (cross-platform)
- `android/` - Flutter UI prototype source
- `core/`, `networking/`, `signaling-server/` - Rust modules/prototypes
- `LINKCTRL-Android.apk` - Android APK file (also in Releases)
- `LINKCTRL-Windows.zip`, `LINKCTRL-Linux.zip`, `LINKCTRL-macOS.zip` - PC packages (also in Releases)

## Build from Source (developers)

### Native Android APK (Termux-friendly toolchain)
```bash
cd native-android
bash build.sh
# output: build/LINKCTRL.apk
```

### Desktop Java JAR
```bash
cd desktop-java
mkdir -p build/classes dist
find src -name "*.java" > build/sources.txt
javac -source 8 -target 8 -d build/classes @build/sources.txt
jar cfm dist/LINKCTRL-Desktop.jar manifest.mf -C build/classes .
```

## Security Notes
- Use Local Mode on trusted networks only (same Wi-Fi/LAN)
- PC screen-control link is protected by a random token and the desktop server rejects non-local-network clients
- Approve only devices/codes you recognize
- Owner can kick/disconnect any active session immediately
- Connection events generate notifications/logs
- For best security, use on your own private Wi-Fi (not public hotspots). Screen-control traffic is local-network HTTP with token gating (not internet-grade TLS/E2EE yet).

## License
See repository files.
