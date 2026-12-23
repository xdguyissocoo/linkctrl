# LINKCTRL

LINKCTRL is a cross-platform remote-control project (Android + Windows/Linux/macOS desktop companion) with a premium dark cybersecurity UI and local-network (same Wi-Fi/LAN) mode.

## Download (APK + PC versions)

**Releases (download here):** https://github.com/xdguyissocoo/linkctrl/releases/latest

Release assets:
- `LINKCTRL-Android.apk` (Android — **recommended**, lower Play Protect detection; phone → PC screen view/control)
- `LINKCTRL-Android-Full.apk` (Android — optional full two-way build, adds PC → phone reverse control; more likely to trigger Play Protect)
- `LINKCTRL-Windows.zip` (Windows)
- `LINKCTRL-Linux.zip` (Linux)
- `LINKCTRL-macOS.zip` (macOS)

---

## Android Installation Guide (APK)

1. Go to the Releases page: https://github.com/xdguyissocoo/linkctrl/releases/latest
2. Download **`LINKCTRL-Android.apk`** (recommended) — or `LINKCTRL-Android-Full.apk` only if you also want PC → phone control
3. **Uninstall any previously installed LINKCTRL first** (the signing key changed, so Android won't update over the old install)
4. Open the APK on your Android device and install it
5. If Android blocks it, allow **Install unknown apps** for your browser/file manager

**Notes:**
- This APK build targets Android 5.0+ (API 21+).
- The two Android APKs use different signing keys; only one can be installed at a time. Uninstall one before switching to the other.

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

### How to view/control Android phone from PC (reverse, `LINKCTRL-Android-Full.apk` only)
1. On Android, install `LINKCTRL-Android-Full.apk` → open LINKCTRL → **Remote Session** → **Let PC Control This Phone (reverse)** → tap **Start Phone Screen Sharing** and grant the screen-capture permission. On Android 14+, choose **Entire screen** (the app requests whole-display capture automatically; do not select a single app).
2. Enable **LINKCTRL** in Android **Accessibility settings** (tap "Accessibility On/Off") so the PC mouse can send taps, drags, swipes, scroll and Back/Home/Recents keys.
3. For PC keyboard typing: tap **Enable Keyboard**, toggle on **LINKCTRL Keyboard**, then tap **Select Keyboard** and choose **LINKCTRL Keyboard** as the active input method.
4. Tap **Copy Phone Link** (or read the link shown) and paste it into the **Android phone link** field in LINKCTRL Desktop on your PC.
5. Click **Control Android Phone** on the PC: a live whole-phone window opens. Click/drag/tap to control, move the mouse for a pointer, scroll wheel to scroll, right-click = Back, middle-click = Home, double-click = double-tap; type directly on your PC keyboard (or use the text box + Enter/Space/Del/arrow buttons). Click **Screen Only** for a full-screen phone view (Esc restores controls).
6. On the phone, tap **Stop Phone Control / Revoke Token** (or the ongoing notification) to end immediately. Sessions also auto-expire after 10 minutes.

### PC Notes (all OS)
- Use **Local Mode** (same Wi-Fi/LAN) for both devices.
- Allow firewall prompts on first run (UDP `17830`, TCP `17831`, TCP `17832` for PC screen share, TCP `17833` for phone screen share).
- If a stranger connects, use **Kick Stranger / Disconnect**.
- macOS may require Accessibility + Screen Recording permissions for Java to control/view screen.
- Some Linux Wayland sessions may limit screenshot/input automation (X11 works best).

---

## Features Included in Current Builds

### Android native APK (`native-android/`, `bash build.sh` = Full, `bash build.sh lite` = recommended low-detection build)
- Dark cybersecurity UI (purple/blue accents)
- Screens: Dashboard, Pair Device, Connected Devices, Remote Session, File Transfer, Settings, Security & Permissions
- **Local mode only (same network/LAN checks)**
- 6-digit pairing code + incoming connection approval
- **Device connected notifications** (system notification + in-app alerts)
- **Kick Stranger / Disconnect** owner control
- Local session/control channel (chat/text/tap/back/home) + file-offer metadata
- **PC screen view/control** in immersive full screen (only the PC screen shown) — in both builds
- **Full build only:** Whole-phone screen sharing server (MediaProjection whole default display on Android 14+, random token, 10-minute expiry, owner stop/revoke), Accessibility mouse/touch injector (taps, drags, swipes, scroll, double-tap, Back/Home/Recents/Notifications/Quick Settings — does not read window content or other apps), and optional companion **LINKCTRL Keyboard** (IME) for PC keyboard typing

### Desktop companion (Windows/Linux/macOS)
- Local network device discovery
- Pair request/approval flow
- Connection notifications
- Chat / remote text channel
- **Kick Stranger / Disconnect**
- **PC screen share/control server** (Java Robot, token + LAN-only)
- **Android phone screen viewer/controller** (live whole-phone JPEG stream + interactive mouse click/drag/scroll/double-tap/right-click Back + PC keyboard typing)

> Note: Both directions use local-network HTTP with random tokens and LAN-only checks, not internet-grade TLS/E2EE. OS permissions (screen capture / accessibility) are required.

---

## Repo Contents

- `native-android/` - Native Android Java source (buildable with `aapt2/javac/d8/apksigner`)
- `desktop-java/` - Desktop Java source (cross-platform)
- `android/` - Flutter UI prototype source
- `core/`, `networking/`, `signaling-server/` - Rust modules/prototypes
- `LINKCTRL-Android.apk` - Recommended low-detection Android APK (also in Releases)
- `LINKCTRL-Android-Full.apk` - Full two-way Android APK with PC→phone reverse control (also in Releases)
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

## Google Play Protect warning (sideloaded APK)
LINKCTRL is an open-source local remote-control app. Some builds match Play Protect's heuristic for remote-access tools even though the app only works on your own Wi-Fi and never collects data.

To minimize detection, use **`LINKCTRL-Android.apk`** (recommended): it is release-signed and contains **no Accessibility service, no MediaProjection/screen capture on the phone, and no listening HTTP server on the phone**. It keeps phone → PC full-screen viewing/control, pairing, notifications, and kick.

`LINKCTRL-Android-Full.apk` adds PC → phone reverse control (Accessibility gestures + MediaProjection + local control server). Those three features together are the main reason Play Protect blocks the app, so the Full build is still likely to be flagged.

Verify the APK you downloaded matches its SHA-256:

```
27dbbad9013cc0937e07188ed1828f9735edf7b1fbea267bf3e38f742929e9d1  LINKCTRL-Android.apk
c290bc4834bcc80aa96b42239285ce0238d6105ae8cab6ab3581a997724bf878  LINKCTRL-Android-Full.apk
```

Install steps when Play Protect blocks the install:
1. If you see **"Install anyway" / "Install unknown app"**: tap **Details** or **More info** → **Install anyway**. (Installing outside the Play Store requires allowing your Files/browser app under *Settings → Apps → Special access → Install unknown apps*.)
2. If it says **"Blocked by Play Protect"**: open **Play Store** → tap your profile icon → **Play Protect** → gear icon → temporarily turn **Scan apps with Play Protect** **off** → install the APK → turn scanning back **on**.
3. Because the signing key changed from debug to release, **uninstall any older LINKCTRL APK first** before installing this one (Android will not overwrite an app signed with a different key).
4. If you don't want to enable the Accessibility service, you can still use phone→PC screen control; PC→phone taps/swipes/keys require enabling LINKCTRL in Android Accessibility settings.

Open-source audit: https://github.com/xdguyissocoo/linkctrl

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
