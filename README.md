# CrownOS Mac patches

Mac-specific fixes for the CrownOS workspace that are waiting on upstream changes. The CrownOS
Mac package build checks out this repository and applies the patches before building packages.

| Path | Contents |
|---|---|
| [`crownos-mac-fixes/`](crownos-mac-fixes) | Workspace patches for the Crown compositor and CrownConnect file sharing |
| [CrownOS iOS file sharing](https://github.com/Crown-OS/crownos-ios-fileshare) | CrownLink iPhone app, FFSPKit, protocol spec and interop checks |

The patches cover:

- [`crownpositor` PR 32](https://github.com/Crown-OS/crownpositor/pull/32): render on the GPU when
  Apple silicon's display controller has no render node.
- [`ffsp-protocol` PR 2](https://github.com/Crown-OS/ffsp-protocol/pull/2): confirm new devices and
  accept files before writing them.
- [`fileshare-linux` PR 2](https://github.com/Crown-OS/fileshare-linux/pull/2): confirm device links
  and incoming files, harden Bluetooth pairing and add iPhone USB tethering.

To apply the fixes to a CrownOS workspace checkout:

```sh
git clone --recurse-submodules https://github.com/Crown-OS/crownos.git
git clone https://github.com/Crown-OS/crownos-mac-patches.git
crownos-mac-patches/crownos-mac-fixes/apply.sh crownos
```

The fileshare-linux change depends on the ffsp-protocol change. The compositor patch applies to an
independent component. Remove a patch when its upstream change is merged and the workspace pins
include it.
