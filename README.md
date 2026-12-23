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

### How to view/control PC screen from phone (full screen, in-app)
1. Start LINKCTRL Desktop on your PC (double-click the launcher).
2. On the PC app, copy the **Phone screen link** shown at the top (includes random token).
3. Make sure phone and PC are on the **same Wi-Fi/LAN**.
4. On Android, open LINKCTRL → **Remote Session** → paste the PC link → **Open PC Screen (Full Screen)**.
5. You see **only the PC screen** (immersive full screen, no buttons or extra keys). Tap/click and drag directly on the screen to control the PC.
6. Press Back to leave the screen view.

### How to view/control Android phone from PC (reverse)
1. On Android, open LINKCTRL → **Remote Session** → **Let PC Control This Phone (reverse)** → tap **Start Phone Screen Sharing** and grant the screen-capture permission.
2. Enable **LINKCTRL** in Android **Accessibility settings** (tap "Accessibility On/Off") so the PC can send taps, swipes and Back/Home/Recents keys.
3. Tap **Copy Phone Link** (or read the link shown) and paste it into the **Android phone link** field in LINKCTRL Desktop on your PC.
4. Click **Control Android Phone** on the PC: a live phone-screen window opens. Click/drag/tap on it to control your phone, use Back/Home/Recents buttons, send text, or click **Screen Only** for a full-screen phone view (Esc or double-click restores controls).
5. On the phone, tap **Stop Phone Control / Revoke Token** (or the ongoing notification) to end immediately. Sessions also auto-expire after 10 minutes.

### PC Notes (all OS)
- Use **Local Mode** (same Wi-Fi/LAN) for both devices.
- Allow firewall prompts on first run (UDP `17830`, TCP `17831`, TCP `17832` for PC screen share, TCP `17833` for phone screen share).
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
- **PC screen view/control** in immersive full screen (only the PC screen shown)
- **Phone screen sharing server** (MediaProjection, random token, 10-minute expiry, owner stop/revoke)
- **Accessibility input injector** (taps, swipes, Back/Home/Recents/Notifications/Quick Settings, focused-field text)

### Desktop companion (Windows/Linux/macOS)
- Local network device discovery
- Pair request/approval flow
- Connection notifications
- Chat / remote text channel
- **Kick Stranger / Disconnect**
- **PC screen share/control server** (Java Robot, token + LAN-only)
- **Android phone screen viewer/controller** (live JPEG stream + click/drag/tap/swipe/keys/text)

> Note: Both directions use local-network HTTP with random tokens and LAN-only checks, not internet-grade TLS/E2EE. OS permissions (screen capture / accessibility) are required.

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
- Both screen-control links are protected by random tokens; both servers reject non-local-network clients
- Phone screen sharing requires explicit owner screen-capture consent, optional paired-device IP lock, expiry after 10 minutes, and can be revoked instantly from the phone/notification or via Kick
- Approve only devices/codes you recognize
- Owner can kick/disconnect any active session immediately
- Connection events generate notifications/logs
- For best security, use on your own private Wi-Fi (not public hotspots). Screen-control traffic is local-network HTTP with token gating (not internet-grade TLS/E2EE yet).

## License
See repository files.
