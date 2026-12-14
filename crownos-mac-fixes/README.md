# File share fixes for CrownOS on Apple Silicon Macs

On a Mac, CrownOS runs as Linux (the crownos-mac image on top of Aurora), so file sharing is the
same `fileshare-linux` app and `ffsp-protocol` engine as on a PC, compiled for aarch64 by the
crownos-mac **CrownOS packages** action. These are the Linux-side fixes, as patches against the
commits the CrownOS workspace's `main` points to:

| Folder | Patch | Upstream PR |
|---|---|---|
| `crownos-iso/` | Start the Apple N1 Wi-Fi and Bluetooth radio on M5 Macs at boot (`crownos-n1-radio.service` in crownos-base). Remove it when [aurora-silicon/linux#4624](https://github.com/aurora-silicon/linux/pull/4624) is in `linux-aurora`; until then it is harmless | None yet |
| `crownpositor/` | Render on the GPU when the display controller has no render node | [Crown-OS/crownpositor#32](https://github.com/Crown-OS/crownpositor/pull/32) |
| `ffsp-protocol/` | Ask before trusting a new device, and write nothing before Accept | [Crown-OS/ffsp-protocol#2](https://github.com/Crown-OS/ffsp-protocol/pull/2) |
| `fileshare-linux/` | Ask before linking a new phone or taking a file; tighten Bluetooth pairing (also adds the `usbnet` iPhone USB tether medium). 0002–0003: announce on mDNS (`_crowncrate._tcp`, with a `pair=1` record) so CrownLink lists the computer under "On this network" | [Crown-OS/fileshare-linux#2](https://github.com/Crown-OS/fileshare-linux/pull/2); mDNS: none yet |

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
