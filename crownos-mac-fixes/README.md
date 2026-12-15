# File share fixes for CrownOS on Apple Silicon Macs

On a Mac, CrownOS runs as Linux (the crownos-mac image on top of Aurora), so file sharing is the
same `fileshare-linux` app and `ffsp-protocol` engine as on a PC, compiled for aarch64 by the
crownos-mac **CrownOS packages** action. These are the Linux-side fixes, as patches against the
commits the CrownOS workspace's `main` points to:

| Folder | Patch | Upstream PR |
|---|---|---|
| `crownos-iso/` | Start the Apple N1 Wi-Fi and Bluetooth radio on M5 Macs at boot (`crownos-n1-radio.service` in crownos-base). Remove it when [aurora-silicon/linux#4624](https://github.com/aurora-silicon/linux/pull/4624) is in `linux-aurora`; until then it is harmless. 0002: install v4l2loopback and load it as the "CrownLink Camera" device, so the iPhone camera shows in camera apps | None yet |
| `crownlink-linux/` | 0002: `crownlink-ctl`, a command that starts and stops a linked phone's camera (`crownlink-ctl camera [front]`) and microphone (`crownlink-ctl mic`). No CrownOS app calls these IPC methods yet. (0001 is the audit fix below.) | None yet |
| `llts-protocol/` | Build `llts-android` for iOS: a C surface (`capi` feature, `include/llts.h`) with the same calls as the JNI bridge, and a media inbox where the iOS app pushes H.264 and microphone PCM for CrownLink camera and mic. The Android build does not change | None yet |
| `crownpositor/` | Render on the GPU when the display controller has no render node. 0002: send no `crownos_surface_visibility_v1` state before a window's first frame. Since crownpositor 9016d64 (#23) such a window was reported hidden, crownui paused drawing, and no crownui app window ever appeared | [Crown-OS/crownpositor#32](https://github.com/Crown-OS/crownpositor/pull/32); 0002: none yet |
| `ffsp-protocol/` | Ask before trusting a new device, and write nothing before Accept | [Crown-OS/ffsp-protocol#2](https://github.com/Crown-OS/ffsp-protocol/pull/2) |
| `fileshare-linux/` | Ask before linking a new phone or taking a file; tighten Bluetooth pairing (also adds the `usbnet` iPhone USB tether medium). 0002–0003: announce on mDNS (`_crowncrate._tcp`, with a `pair=1` record) so CrownLink lists the computer under "On this network" | [Crown-OS/fileshare-linux#2](https://github.com/Crown-OS/fileshare-linux/pull/2); mDNS: none yet |

### Extra components

`apply.sh` first clones each repository in [`extra-components.list`](extra-components.list) into
the workspace, so the Mac packages build compiles and packages it like a submodule:

| Component | Package |
|---|---|
| [`crownos-phone-control`](https://github.com/Crown-OS/crownos-phone-control) (`main`) | `crownos-phone-control`: `iphone-control`, control of an iPhone or iPad (iOS 27 and later) from AI agents over USB or Wi-Fi, with its systemd user service. Built with its own `packaging/PKGBUILD`. The developer disk image is not included: users take it from their own Xcode, and must verify the Xcode license (EULA) for their use |

### Security audit fixes (High findings)

One patch per component, against the workspace pin of that component. None of these is upstream
yet. Each fixes the High findings of the CrownOS security audit named in its commit message.

| Folder | Fixes |
|---|---|
| `crownbar/` | Screen-share state is trusted only from the CrownOS portal (audit 1, 2) |
| `crowndock/` | Pins and runs only installed application entries (H1) |
| `crownlink-linux/` | A peer's cursor needs a shared edge; a peer's dial request asks first (F1, F5) |
| `crownos-android/` | `waydroid0` reaches only DHCP and DNS on the host (1) |
| `crownos-appstore/` | Downloaded index is validated; HTTPS only, no redirects (part of 2) |
| `crownos-config/` | A bad key drops only that key; trust list fails closed; save keeps damaged files (H1, H2) |
| `crownos-diskmanager/` | Offline ext resize repairs first; grow checks first (1) |
| `crownos-files/` | Only the user's own trash on shared mounts; restores stay on their mount (1, 2). 0002: jemalloc works with 16 KiB pages |
| `crownos-home/` | Dropped files are never written through a link (1) |
| `crownos-inference/` | Metadata nesting and block count capped; server survives accept errors (1, 2, 3) |
| `crownos-plugins/` | Static contributions wait for consent; grants follow the capability scope (1, 2, 3) |
| `crownos-preview/` | GIF memory capped; SVG cannot read other files (F1) |
| `crownos-settings/` | Saved Wi-Fi keeps its security; saves write only changed keys (1, 2) |
| `crownos-theme-engine/` | No newlines in GTK or Qt settings files (A1) |
| `crownos-visual-context-engine/` | A window that turns private is forgotten (1) |
| `crownos-waydroid-hwc/` | Window titles and clipboard transfers bounded (1, 2) |
| `crownotify/` | Notification bus name kept; `desktop-entry` must be a file name (F1, F2) |
| `crownpaper/` | Oversized images, crafted video and FIFOs no longer crash or freeze it (1, 2, 3) |
| `crownui/` | Agents cannot press keys into password fields (2) |
| `migration-assistant/` | Staging partition works (`partx`); payload links refused (F1, part of F3) |
| `suja/` | Commands, secret reads and local fetches need a yes (1, 2) |
| `xdg-desktop-portal-crownos/` | Portal bus names kept; the bar interface answers only crownbar (1, 2) |

`crownos-settings` and `crownos-plugins` build against the patched `crownos-config`, which
`apply.sh` patches in the same workspace. Every patch was checked on 2026-12-14:

- `apply.sh` applies all of them, with the three patches above, to clean checkouts at the
  workspace pins, and each result is the tree that was tested.
- Each Rust component: `cargo clippy --all-targets` and `cargo test` in an aarch64 Linux
  container, built against the patched siblings. Failures that are also on the pins
  (migration-assistant `oobe_mirror` and widget snapshots, a timing test in crownos-files)
  are not from these patches.
- Not run: `crownos-waydroid-hwc` (only its new helper was compiled and tested; the HWC needs
  the Android NDK), the `crownos-android` firewalld files (XML lint only), and the
  diskmanager change against a real UDisks.

The FFSP and fileshare commits carry `Signed-off-by` lines. The fileshare-linux patch needs the
ffsp-protocol one (`LinkPolicy`, `ConfirmLink`, `max_receive_bytes`); the compositor patch applies
to its independent workspace component.

## What they change

- **ffsp-protocol:** a device seen for the first time is trusted only after the person confirms
  its six-digit code; a remembered device must keep its key. Nothing is written before Accept:
  bytes go to a hidden part file and the finished file never replaces an existing one. Adds
  handshake timeouts and caps on handshakes, Offer entries, ChunkMap pages, inbound transfers,
  receive size and keepalive echoes.
- **fileshare-linux:** asks on the terminal or in the window (Allow / Refuse) before linking a new
  device and before taking each file; `--expect`, `--trust-new-devices`, `--yes` and `--max-size`.
  The Bluetooth agent is no longer the system default, uses a random PIN per run and authorizes
  only its own service.
- **crownpositor:** keeps scanout on the display controller and renders on the separate GPU render
  node when Apple silicon's display controller has no render node. Other card layouts keep their
  existing render-node selection.

## Applying

```sh
git clone --recurse-submodules https://github.com/Crown-OS/crownos.git
git clone https://github.com/Crown-OS/crownos-mac-patches.git
crownos-mac-patches/crownos-mac-fixes/apply.sh crownos
```

`apply.sh` runs `git am` on each folder's patches in the workspace submodule of the same name. The
CrownOS Mac package workflow checks out this official patch repository and applies its patches
before building. Remove each patch after its upstream change merges and the workspace pins include
it.

## Checked

Against the workspace pins (crownpositor `e0f9d21`, ffsp-protocol `e214fae`, fileshare-linux
`3fd9b8f`, crownui and the other siblings at their pins), on 2026-12-11:

- Both patches apply cleanly, and the result is the same tree as the PR branches.
- `cargo test --release`: ffsp-protocol 203 unit + 5 end-to-end + 11 hostile-peer tests;
  fileshare-linux 19 tests. All pass (x86_64).
- aarch64 (the Mac): ffsp-protocol builds for `aarch64-unknown-linux-gnu`; fileshare-linux and
  its tests type-check for it (`cargo check --all-targets`). Not linked or run on a Mac.

## Not checked on a Mac

- Bluetooth discovery needs `bluetoothd` running. The CrownOS presets (`80-crownos.preset`) and
  crownos-mac's `79-crownos-mac.preset` do not enable `bluetooth.service`; it works only if
  Aurora's own setup enables it.
- The `usbnet` lane needs the kernel's `ipheth` driver and `usbmuxd` to pair with the iPhone.
  `usbmuxd` is not in `crownos-iso/packages/desktop.list`, and whether `linux-aurora` builds
  `ipheth` was not checked. See `../crownos-ios-fileshare/LINUX_IPHETH_GUIDE.md`.
