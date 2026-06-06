# Video Calling Troubleshooting & Testing Checklist

This project uses **Jitsi Meet Flutter SDK** (`jitsi_meet_flutter_sdk`). Use this checklist to identify issues and confirm video/audio connectivity.

---

## 1) Confirm you are joining with valid parameters
1. Go to the screen where you enter/start the consultation.
2. Ensure **Meeting ID / roomId** is not empty.
3. Ensure **Display Name / userName** is not empty.

### Where to verify in code
- `lib/consultation/video_call_screen.dart`
  - `resolvedRoomId` and `resolvedUserName` are derived from constructor OR `ModalRoute` arguments.
- `lib/screens/appointments/appointment_management_screen.dart`
  - `Navigator.pushNamed(... '/video_call', arguments: { 'roomId': ..., 'userName': ... })`

**If you ever reach `/video_call` without arguments, joining won’t test real video.**

---

## 2) Permissions (critical)

### Android
- Ensure `android/app/src/main/AndroidManifest.xml` contains:
  - `android.permission.CAMERA`
  - `android.permission.RECORD_AUDIO`

### iOS (must-do)
On iOS, without usage description strings, camera/mic access is denied.

Confirm `ios/Runner/Info.plist` includes:
- `NSCameraUsageDescription`
- `NSMicrophoneUsageDescription`

---

## 3) Two-device join test (most reliable)
Do this on real devices (or emulator + real device):

1. Device A: open the app → start consultation → join.
2. Device B: same → join the **exact same roomId**.
3. On both devices:
   - Confirm camera preview works.
   - Confirm a remote participant tile appears.
   - Perform a voice test (talk to confirm audio is working).

### Pass criteria
- Both local camera and remote video are visible on both devices.
- Audio works both directions.

### Fail scenarios → likely causes
- **No remote video on either device**: roomId mismatch, permissions, or network/WebRTC blocked.
- **Local preview works but remote doesn’t**: signaling/WebRTC negotiation failing (often network/TURN).
- **Audio only fails**: RECORD_AUDIO/permissions or mic access issues.

---

## 4) Add diagnostics (recommended)
Temporarily add logs/status in `VideoCallScreen` before calling `joinMeeting()`:
- roomId
- userName

And optionally show a status message/snackbar like:
- “Joining…”
- “Joined” (if SDK provides a callback)
- “Join failed: <error>”

---

## 5) Network/WeRTC sanity
If everything is configured and still fails:
- Try a different network (mobile data vs Wi-Fi)
- Avoid VPN/corporate firewall for testing
- Re-test on another pair of devices

---

## Files to inspect
- `lib/consultation/video_call_screen.dart`
- `lib/consultation/consultation_service.dart`
- `lib/screens/appointments/appointment_management_screen.dart`
- `ios/Runner/Info.plist`
- `android/app/src/main/AndroidManifest.xml`

