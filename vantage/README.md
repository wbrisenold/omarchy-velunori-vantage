# Vantage GPU boot profiles

[Vantage](https://github.com/vorssaint/vorssaint-utils) is Vorssaint's control
centre for Omarchy. Its **GPU boot profiles** page (`gpu-boot`) shows the active
profile only. This adds two working actions:

- **AMD GPU** — set the Limine default entry to `Omarchy/linux-t2-amd` and reboot.
- **Intel only** — set the default entry to `Omarchy/linux-t2` and reboot.

Both save the open windows first. Omarchy's session-restore service reopens them
after login, because each boot entry carries its own `session_restore=` marker
on the kernel command line.

Built for Vantage 3.4.6 on a MacBookPro15,1 (Intel UHD 630 + Radeon Pro), Limine
12.11.3. Vantage is not affiliated with this repository.

## Why not `systemctl reboot --boot-loader-entry`

Limine writes the boot loader entry list as UTF-16. systemd reads it as plain
bytes, so logind answers `Boot loader entry is not known`. The helper writes
`default_entry:` in `limine.conf` instead, which Limine reads itself.

## Install

1. Copy the helper and allow it without a password for the two fixed arguments:

```bash
install -m 755 -D omarchy-gpu-profile /usr/local/bin/omarchy-gpu-profile
echo "$USER ALL=(root) NOPASSWD: /usr/local/bin/omarchy-gpu-profile amd, /usr/local/bin/omarchy-gpu-profile intel" \
  > /etc/sudoers.d/omarchy-gpu-profile
chmod 0440 /etc/sudoers.d/omarchy-gpu-profile
visudo -cf /etc/sudoers.d/omarchy-gpu-profile
```

2. In the Vantage plugin folder, replace the `gpu-boot` block in `Panel.qml`'s
`rows()` with:

```qml
    if (root.activeModule === "gpu-boot") {
      var gpuProfile = (root.metrics && root.metrics.gpu && root.metrics.gpu.profile) ? String(root.metrics.gpu.profile) : "intel"
      rows.push({ glyph: "󰢮", title: "Active profile", caption: "Chosen by the boot entry for this boot", value: gpuProfile === "amd" ? "AMD" : "Intel only", kind: "value" })
      rows.push({ kind: "header", title: "Switch profile" })
      if (gpuProfile === "amd")
        rows.push({ glyph: "󰢮", title: "Intel only", caption: "Reboot on the Intel GPU; your open apps reopen after login", kind: "button", actionText: "Reboot", act: "gpu-profile", arg: "intel" })
      else
        rows.push({ glyph: "󰢮", title: "AMD GPU", caption: "Reboot with the Radeon enabled; your open apps reopen after login", kind: "button", actionText: "Reboot", act: "gpu-profile", arg: "amd" })
      rows.push({ glyph: "󰒓", title: "Boot entries", caption: "Omarchy/linux-t2 (Intel) and Omarchy/linux-t2-amd (AMD)", kind: "value" })
      return rows
    }
```

3. In `vantage.py`, add this before `perform_action`:

```python
SESSION_RESTORE = Path.home() / ".local/bin/omarchy-session-restore"
GPU_HELPER = "/usr/local/bin/omarchy-gpu-profile"


def current_gpu_profile() -> str:
    try:
        cmdline = Path("/proc/cmdline").read_text()
    except OSError:
        cmdline = ""
    return "amd" if "session_restore=amd" in cmdline else "intel"


def reboot_into_gpu_profile(target: str) -> None:
    if target not in {"amd", "intel"} or current_gpu_profile() == target:
        return
    # Snapshot the open windows so the session-restore unit reopens them after
    # login. It reads the session_restore= value from the new boot profile.
    try:
        subprocess.run([str(SESSION_RESTORE), "once"], check=False, timeout=8)
    except (OSError, subprocess.SubprocessError):
        pass
    result = subprocess.run(
        ["/usr/bin/sudo", "-n", GPU_HELPER, target],
        check=False, timeout=20,
    )
    if result.returncode != 0:
        subprocess.run(
            ["omarchy-notification-send", "-u", "critical", "Reboot failed",
             "The GPU profile did not change. Check the boot entry and the helper."],
            check=False, timeout=5,
        )
```

and dispatch it at the top of `perform_action`:

```python
    if name == "gpu-profile" and args:
        reboot_into_gpu_profile(args[0])
```

4. Restart the shell and check both entries before the first reboot:

```bash
/usr/local/bin/omarchy-gpu-profile amd --check
```

The helper keeps a one-time copy of the boot config at
`limine.conf.before-gpu-profile`. A kernel update can rewrite `limine.conf` and
drop `default_entry`; click the button again to restore it.

## Desktop-only parts

`~/.local/bin/omarchy-session-restore` and the
`omarchy-session-restore.service` user unit are part of the desktop, not this
patch. Without them the boot profile still switches, but apps do not reopen.
