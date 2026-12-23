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
#### Option A: Download ZIP (easy)
1. Open Releases: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download `LINKCTRL-Windows.zip`
3. Extract it
4. Double-click `run-linkctrl-windows.bat`

#### Option B: Git clone
```bash
git clone https://github.com/xdguyissocoo/linkctrl.git
cd linkctrl
```
Then extract `LINKCTRL-Windows.zip` and run `run-linkctrl-windows.bat`.

### Linux (includes git clone method)
#### Option A: Download ZIP
1. Open Releases: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download `LINKCTRL-Linux.zip`
3. Extract it
4. Run:
```bash
chmod +x run-linkctrl-linux.sh
./run-linkctrl-linux.sh
```

#### Option B: Git clone (Linux)
```bash
git clone https://github.com/xdguyissocoo/linkctrl.git
cd linkctrl
unzip LINKCTRL-Linux.zip -d LINKCTRL-Linux
cd LINKCTRL-Linux
chmod +x run-linkctrl-linux.sh
./run-linkctrl-linux.sh
```

If Java is missing (Ubuntu/Debian):
```bash
sudo apt update
sudo apt install -y openjdk-17-jre
```

### macOS
#### Option A: Download ZIP
1. Open Releases: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download `LINKCTRL-macOS.zip`
3. Extract it
4. Run `run-linkctrl-mac.command` (or `java -jar LINKCTRL-Desktop.jar`)

#### Option B: Git clone
```bash
git clone https://github.com/xdguyissocoo/linkctrl.git
cd linkctrl
unzip LINKCTRL-macOS.zip -d LINKCTRL-macOS
cd LINKCTRL-macOS
chmod +x run-linkctrl-mac.command
./run-linkctrl-mac.command
```

### PC Notes (all OS)
- Use **Local Mode** (same Wi-Fi/LAN) for both devices.
- Allow firewall prompts on first run (UDP `17830`, TCP `17831`).
- If a stranger connects, use **Kick Stranger / Disconnect**.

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
- Use Local Mode on trusted networks only
- Approve only devices/codes you recognize
- Owner can kick/disconnect any active session immediately
- Connection events generate notifications/logs

## License
See repository files.
