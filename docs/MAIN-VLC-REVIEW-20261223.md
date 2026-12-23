# Main VLC launcher portability review

23 December 2026 — **Draft/HOLD host-only change**.
Base is the already published portrait source
[`12a2a77a737278d9681f02477bd1bf803178c517`](https://github.com/techrote/cyd-diviner/commit/12a2a77a737278d9681f02477bd1bf803178c517),
on `codex/cyd-native-portrait`. [#6](https://github.com/techrote/cyd-diviner/pull/6)
is already merged. [#7](https://github.com/techrote/cyd-diviner/pull/7) and
[#8](https://github.com/techrote/cyd-diviner/pull/8) remain distinct drafts.

The carried `Diviner-VLC-open.patch` (SHA-256
`41701f8a4306fcd027d293c8593e968602de43c07c2e6096e1b78e1bd6b2653e`)
is a small useful cleanup: compute the repository-relative plugin default
after parameter binding when `PluginDirectory` was omitted. Explicit caller
directories keep their meaning. No personal shortcut, absolute owner path,
machine-specific VLC option or firmware change is included.

Windows PowerShell-compatible host harness exercised omitted and explicit
plugin directories (including spaces), explicit COM/cache arguments and
restoration of `VLC_PLUGIN_PATH`. All checks PASS with `Start-Process` mocked;
no VLC process or serial endpoint was opened. This verifies path selection
and environment lifetime, not live audio decoding or a new firmware build.

Native portrait example source and its existing previews remain openable on
the published portrait ref; this launcher cleanup is review-only. Related USB
audio is the existing [USBaudio-ESP32S3 #75](https://github.com/techrote/USBaudio-ESP32S3/pull/75),
**draft, not merged**; no duplicate upload was made.
