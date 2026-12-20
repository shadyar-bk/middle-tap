# MiddleTap development

- Keep the Swift droplet ID, manifest and bundle metadata aligned. Use DroppyKit settings controls and leave the placeholder artwork alone unless asked.
- Follow README.md for setup and verification. Keep the pinned SDK outside the repo. Run `bash Tools/build.sh` for changes. The host supplies DroppyKit at runtime. Never ship SwiftPM output or vendor SDK files.
- Keep activation opt-in. Process contacts in memory, cancel uncertain gestures and stop callbacks on deactivation. Cover gesture changes with synthetic frames in Tests/main.swift. Never post real clicks in tests.
- For UI work, inspect light and dark harness screenshots. For Store work, run the SDK lint and full validation, report unresolved findings and never add waivers without approval.
- Keep local configuration private. Ask before installing, submitting or publishing.
- Preserve hand-written project guidance during updates.
