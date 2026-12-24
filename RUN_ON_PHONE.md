# Run the Bookstore App on a Real Android Phone

Two ways to run the app on a real phone (not an emulator):

1. **Wireless** (Android 11 or newer, no cable)
2. **USB cable**

The app uses **Firebase** (Auth + Firestore), so the phone needs an **internet connection** in both ways.

---

## Before you start (both ways)

1. Open a terminal in the project folder:
   ```
   cd "C:\Users\sh708\OneDrive\Desktop\projects\year 3\bookstore"
   ```
2. Check that Flutter works:
   ```
   flutter doctor
   ```
   The **Android toolchain** line must have a green tick. (The Visual Studio warning does not matter for Android.)
3. Turn on **Developer options** on the phone:
   - Settings → About phone → tap **Build number** 7 times.
   - Enter your PIN if asked. You will see "You are now a developer".

---

## Way 1: Wireless (first choice)

**Needs:** Android 11 or newer. The phone and the PC must be on the **same Wi-Fi**.

### Steps

1. On the phone: Settings → **Developer options** → turn on **Wireless debugging**.
   Tap **Allow** when it asks about the network.
2. Tap the words **Wireless debugging** (not just the switch) to open its page.
3. Tap **Pair device with pairing code**. A window shows:
   - an IP address and port, for example `192.168.1.20:37215`
   - a 6-digit pairing code

   Keep this window open.
4. On the PC, in the terminal, run:
   ```
   adb pair 192.168.1.20:37215
   ```
   Use the IP:port from the pairing window. Type the 6-digit code when asked.
   You should see `Successfully paired`.
5. Close the pairing window. On the main **Wireless debugging** page, look at **IP address & Port**.
   This port is **different** from the pairing port. Connect with it:
   ```
   adb connect 192.168.1.20:41234
   ```
   You should see `connected to ...`.
6. Check that Flutter sees the phone:
   ```
   flutter devices
   ```
   Your phone should be in the list.
7. Run the app:
   ```
   flutter run -d <device-id>
   ```
   If the phone is the only Android device, `flutter run` is enough.

### If something goes wrong (wireless)

| Problem | What to do |
|---|---|
| `adb` is not recognized | `adb` is in the Android SDK folder. Use the full path, usually `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`. Run `flutter doctor -v` to see the SDK location. |
| There is no "Wireless debugging" option | The phone is older than Android 11. Use **Way 2 (USB)**. |
| Pairing fails or times out | The pairing code and port change each time. Close the window and tap **Pair device with pairing code** again. Make sure the PC and phone are on the same Wi-Fi. |
| The PC and phone are on the same Wi-Fi but cannot connect | Some university or public Wi-Fi networks block device-to-device traffic. Use your phone's hotspot for the PC, or use **Way 2 (USB)**. |
| `connect` fails or says "connection refused" | Use the port on the **main** Wireless debugging page, not the pairing port. Turn Wireless debugging off and on, then try again. |
| The phone is not in `flutter devices` | Run `adb devices`. If it says `offline` or `unauthorized`, run `adb kill-server`, then `adb connect ...` again, and tap **Allow** on the phone. |
| The connection drops after a while | Wireless debugging turns off when you change Wi-Fi or restart the phone. Connect again with step 5. |

---

## Way 2: USB cable (second choice)

**Needs:** a USB cable that carries **data** (some cables only charge).

### Steps

1. On the phone: Settings → **Developer options** → turn on **USB debugging**.
2. Plug the phone into the PC.
3. On the phone, set the USB mode to **File transfer (MTP)** if it asks.
4. A prompt "Allow USB debugging?" appears. Tick **Always allow from this computer** and tap **Allow**.
5. Check that Flutter sees the phone:
   ```
   flutter devices
   ```
6. Run the app:
   ```
   flutter run -d <device-id>
   ```
   In VS Code you can also pick the phone in the device selector (bottom right) and press **F5**.

### If something goes wrong (USB)

| Problem | What to do |
|---|---|
| The phone is not in `flutter devices` | Try another cable (it may be charge-only) and another USB port. |
| No "Allow USB debugging" prompt | Unplug, plug in again, and unlock the phone. In Developer options, tap **Revoke USB debugging authorizations** and reconnect. |
| `unauthorized` in `adb devices` | Tap **Allow** on the phone. If no prompt appears, revoke the authorizations (see above) and reconnect. |
| Windows does not recognize the phone | Install your phone maker's USB driver (Samsung, Xiaomi, Huawei and others have one), or install the "Google USB Driver" from the Android SDK Manager. |
| `adb` is not recognized | Use the full path: `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`. |
| `adb devices` shows `offline` | Run `adb kill-server`, then `adb start-server`, and reconnect the cable. |

---

## If the app starts but Firebase does not work

- Make sure the phone has internet (Wi-Fi or mobile data).
- Firebase console → **Firestore Database → Rules**: make sure they are not expired or set to deny everything.
- Firebase console → **Authentication → Sign-in method**: the method you use (for example Email/Password) must be enabled.
- If you use Google sign-in, add the app's **SHA-1** fingerprint in the Firebase project settings.

---

## If the build fails

Run these, then try again:
```
flutter clean
flutter pub get
flutter run
```
Warnings about the Gradle, AGP or Kotlin version are only warnings. They do not stop the build.

---

## Last resort: install an APK file (no cable, no Wi-Fi pairing)

1. Build it:
   ```
   flutter build apk --release
   ```
2. The file is at `build\app\outputs\flutter-apk\app-release.apk`.
3. Send it to the phone (Google Drive, WhatsApp, or copy over USB).
4. Open it on the phone and allow **Install unknown apps** when asked.

Use the release build for the final hand-in and test it on the phone: log in, load data and save data.
