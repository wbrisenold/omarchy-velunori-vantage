# Omarchy Velunori Vantage

[Velunori](https://github.com/Velunori)'s **Orbit** bar and **Serene** lock screen for [Omarchy](https://github.com/basecamp/omarchy), recoloured from the running Omarchy theme instead of Velunori's own graphite and lavender palette.

![Orbit bar](screenshots/bar.png)

![Serene lock screen](screenshots/lock.png)

The bar is three floating capsules. The lock screen keeps Omarchy's authentication and adds a centred clock. Both read accent, text, background and font from the active Omarchy theme, so a theme switch recolours them without a reload.

## Inspiration and credit

This project is a theme layer, not a fork of the design.

- **[Velunori Bar](https://github.com/Velunori/bar)**, **[Velunori Library](https://github.com/Velunori/lib)** and **[Velunori Lock Screen](https://github.com/Velunori/lockscreen)** — MIT, by the Velunori contributors. The layouts, panels, motion and lock screen are theirs. This project changes the palette and fixes two Omarchy 4.6 API breaks.
- **[Vantage](https://github.com/vorssaint/vorssaint-utils)** by Vorssaint — the control-centre panel this desktop uses. The GPU boot-profile actions in [`vantage/`](vantage/) are an addition for it, offered back upstream.
- **Omarchy** — the shell, the lock service and the theme token API.
- The **vantage** Omarchy theme supplies the colours in the screenshots.

## What this changes

- `lib/design/Tokens.qml` reads accent, text, background and font from `qs.Commons` (`Color`, `Util`, `Style`) instead of fixed hex values.
- `lib/kit/AppearanceEditor.qml` uses theme text colours. The three accent buttons are removed, because the accent now follows the theme.
- `bar/components/Workspaces.qml` draws workspace dots in theme ink and accent.
- `bar/Bar.qml` tints the capsules from the theme background, sets Velunori-only bar API properties only when the host defines them, and drops the `ScreenMoveRemap` type that Omarchy 4.6 removed.
- `lockscreen/LockView.qml` uses theme colours and adds the two properties Omarchy 4.6's lock service expects. The lock service itself stays the host's own file.

Tested on Omarchy 4.6.1-1, Hyprland 0.57.2, 2880×1800 at scale 2.

## Requirements

- Omarchy with the shell plugin API, Quickshell, `git`.
- Pinned upstream: Velunori lib `d4f6fee`, bar `86d605f` (0.5.0), lock `c50e6cb` (0.1.0).

## Install

```bash
git clone https://github.com/wbrisenold/omarchy-velunori-vantage
cd omarchy-velunori-vantage
bash install.sh
```

The script clones the three Velunori repositories into `~/.local/share/velunori`, copies the files in `overlay/` over them, copies the host's `plugins/lock/Service.qml` into the lock clone, and runs Velunori's own installers. It then sets the **Orbit** layout in `shell.json`. `shell.json` backups stay in `~/.config/omarchy`.

Pick the layout again at any time from the bar gear icon or `omarchy-shell velunori settings`.

## Revert

```bash
omarchy plugin enable omarchy.bar
bash ~/.local/share/velunori/lockscreen/scripts/restore-local.sh
```

## Vantage GPU profiles

The Vantage panel's GPU page is information only upstream. This repo adds two actions:

- **AMD GPU** — reboot on the `linux-t2-amd` Limine entry, with the Radeon available.
- **Intel only** — reboot on the default entry, with `apple_gmux.force_igd=1`.

Each action saves the open windows first, then reboots. Omarchy's session-restore service reopens them after login. Vantage itself is by Vorssaint: [github.com/vorssaint/vorssaint-utils](https://github.com/vorssaint/vorssaint-utils). See [`vantage/README.md`](vantage/README.md) for the helper, the panel rows and the patch to `vantage.py`, in case the Vantage author wants them.

## Limits

- Velunori is pinned. A newer upstream release can need new patches.
- An Omarchy update can change the plugin API again.
- The lock screen was checked with `omarchy-shell lock preview`, not by locking the screen.
- The Vantage boot-profile helper was checked for both Limine entries, but the reboot itself was not run during development.

## Licence

MIT for the files in this repository. Velunori's files keep their MIT licence; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
