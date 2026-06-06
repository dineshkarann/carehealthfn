# TODO - Video calling troubleshooting & testing

## Plan
- [ ] Implement missing iOS permission strings in `ios/Runner/Info.plist` (Camera + Microphone usage descriptions)
- [ ] Add temporary debug diagnostics before `joinMeeting()` to confirm `roomId` and `userName` are non-empty
- [ ] Add basic user-facing status text/logs after pressing Join (success/error)
- [ ] Provide step-by-step manual two-device test checklist for confirming WebRTC/video/audio

## Notes
- Ripgrep unavailable in this environment, so searches rely on targeted file reads/search calls.

