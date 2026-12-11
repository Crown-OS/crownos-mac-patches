# Preserved fork-only CrownOS commits

These patches preserve commits found only on personal fork branches. The main branches of these
forks had no commits ahead of their official `Crown-OS` parents; the changes below came from an
unmerged `m5-desktop` branch, except the additional CrownUI branch noted below.

These are archival review material. The Mac package workflow does not apply them. Rebase and review
against the current CrownOS workspace before using any patch. Tool-generated attribution metadata
has been removed from the patches.

| Personal fork | Change | Patch |
|---|---|---|
| `crownbar` | Follow the configured 12/24-hour clock preference | `crownbar-m5-desktop.patch` |
| `crownlauncher` | Add Spotlight-style actions, file and clipboard search | `crownlauncher-m5-desktop.patch` |
| `crownos-clipboard` | Update a clipboard defaults test | `crownos-clipboard-m5-desktop.patch` |
| `crownos-computer-use` | Keep workers alive on EAGAIN and rewind screenshots | `crownos-computer-use-m5-desktop.patch` |
| `crownos-config` | Add M5 desktop configuration settings | `crownos-config-m5-desktop.patch` |
| `crownos-iso` | Add app bundles, Neovim window support and time-server helper | `crownos-iso-m5-desktop.patch` |
| `crownos-settings` | Add Keyboard, Date & Time, Default Apps and display settings | `crownos-settings-m5-desktop.patch` |
| `crownpad` | Scan `/Applications` bundles and hide terminal apps | `crownpad-m5-desktop.patch` |
| `crownui` | Keep paused-window images from filling GPU memory | `crownui-paused-window-image-leak.patch` |

The CrownUI fix branch and its `m5-desktop` branch pointed to the same commit, so it is stored once.
The separate compositor M5 work is preserved under `../m5-desktop/`. The PR 32 production fix is
under `../../crownos-mac-fixes/crownpositor/` and is applied by the package workflow.
