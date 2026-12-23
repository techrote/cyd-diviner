# Main VLC launcher portability review

23 December 2026 â€” **Draft/HOLD host-only change**.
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


## Main real-process qualification

The launcher now accepts an optional `-InputFile` and `-LogFile`, returning the
real process object. Local-file mode uses a hidden dummy VLC interface/output
and exits after the fixture. The existing COM launcher remains the default.
This small host feature makes serial-free qualification reproducible.

Run `tools/vlc/test-runtime.ps1 -VlcPath <clean-VLC-3.0.24-vlc.exe>` after the
plugin build. It starts real Windows VLC for the repository-relative default
plugin path, an explicit path containing spaces, and an invalid-DLL negative
control. The local XSPF points to `cydpcm://host-fixture-invalid`; the plugin's
port validation rejects it before `CreateFileA`, so no serial endpoint opens.
The clean runtime has no preinstalled CYD plugin to contaminate path selection.

**PASS on Main:** both valid directories execute the actual CYD plugin callback;
the invalid-DLL control does not. All three processes exit 0 and restore the
caller's `VLC_PLUGIN_PATH`. A successful process exit alone is not the assertion:
the diagnostic `cydpcm error: Expected a Windows COM port` proves the callback
ran. [Receipt and hashes](evidence/vlc-main-20261223/runtime-receipt.json) and
[bounded diagnostic excerpts](evidence/vlc-main-20261223/bounded-runtime-log.json)
are public; original logs stay local. Audio decoding/serial PCM remain untested.
The Windows CI job runs the same serial-free integration test.

## Cardputer dependency is independently reproducible

The unchanged portrait base `12a2a77` fails before compilation at the same
unavailable registry package, `m5stack/M5GFX 0.2.31`. The upstream 0.2.31 tag
exists at `cd363dde6362ab3f9419661cf3ab7a6b4f06f620`. Pinning that exact Git source
compiles Cardputer on Main: 1,642,987 program bytes / 63,180 static RAM bytes.
[Base/repair receipt](evidence/vlc-main-20261223/cardputer-base-and-repair.json).

The one-line dependency repair is published separately at
[`5506bae6b4495407746090b06658e6535dc83bf1`](https://github.com/techrote/cyd-diviner/commit/5506bae6b4495407746090b06658e6535dc83bf1),
branch `review/main-cardputer-dependency-20261223`, based directly on the
portrait base. No new PR was opened. It is not applied to this host-only PR;
its exact-head hosted run is tracked separately. **#10 remains draft/HOLD and
must not be called all-green while its original dependency is unavailable.**
No firmware was flashed and no hardware was touched.
