# 2026-12-18: Secure Boot enrolled -- DEB-1's held-back step

The operator's physical step, held back on purpose since DEB-1
(2026-12-15), is done: the firmware was tripped to Setup Mode and
the sbctl keys enrolled with Microsoft's vendor keys kept
(`sbctl enroll-keys -m`). Verified live: `sbctl status` reports
Secure Boot enabled and Setup Mode disabled; `bootctl status`
reports Secure Boot enabled.

The staging that made the trip safe (000613) -- every EFI binary
signed and registered before the firmware ever saw the keys -- is
now live protection: sbctl's pacman hook keeps every kernel and
bootloader update signed across the enforced boundary. The
documented recovery stays Clear-keys in firmware (no brick: the
keys live in clearable EFI variables).

The arc this closes: [DEB-1](../stories/DEB-1-debbie-lockdown.md).
