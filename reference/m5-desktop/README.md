# Preserved M5 desktop work

This patch series preserves the additional compositor work formerly on the personal `m5-desktop`
branch. It is not applied by the CrownOS Mac package workflow. It was based on CrownOS compositor
commit `6715cca` and includes split-GPU rendering, frame timing, fullscreen desktops, blur and other
M5 desktop changes. Review and rebase it against the current CrownOS workspace before applying.

The production Mac fix for compositor PR 32 is maintained separately in
`../../crownos-mac-fixes/crownpositor/` and is applied by the package workflow.
