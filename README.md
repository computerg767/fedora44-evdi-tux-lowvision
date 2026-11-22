# fedora44-evdi-tux-lowvision

Clean, flicker-free GNOME desktop tuning and a high-contrast **Tux** Xcursor theme built for **Fedora 44** multi-monitor setups running over **EVDI / DisplayLink** for **20/70 low-vision** comfort.

---

## Why This Exists

Driving multi-monitor layouts through EVDI/DisplayLink while managing eye strain comes with two common pitfalls on GNOME:

* **Framebuffer & redraw flicker:** Enabling GNOME's screen magnifier or pointer locator pulse on EVDI/DisplayLink outputs can cause noticeable visual flicker or extra compositing overhead. This setup intentionally leaves both disabled and relies on clean scaling, dark contrast, warm color temperature, and a `40px` pointer.
* **Small or low-contrast pointers:** Default small cursors get lost across multi-display workspaces. **Tux-Cursor** provides high-contrast black, white, and gold-orange Xcursor bitmaps (`24`, `32`, `48`, and `64` px) with premultiplied alpha so edges stay crisp at `40px`.

---

## What's Inside

```text
fedora44-evdi-tux-lowvision/
├── README.md
├── low_vision_evdi_tune.sh
└── Tux-Cursor/
    ├── index.theme
    └── cursors/
        ├── left_ptr
        ├── default
        ├── arrow
        ├── top_left_arrow
        ├── text
        ├── xterm
        ├── ibeam
        ├── pointer
        ├── hand1
        ├── hand2
        └── openhand
```

---

## Quick Start

1. **Extract the repository archive** into your Git/project directory and enter it:

   ```bash
   unzip -qo fedora44-evdi-tux-lowvision.zip -d ~/Documents/Git-Repos/fedora44-evdi-tux-lowvision
   cd ~/Documents/Git-Repos/fedora44-evdi-tux-lowvision
   chmod +x low_vision_evdi_tune.sh
   ```

2. **Apply settings and install `Tux-Cursor`:**

   ```bash
   ./low_vision_evdi_tune.sh
   ```

   This automatically:
   * Backs up your current `gsettings` values to `~/.config/low-vision-setup-backup/gnome_evdi_backup.txt`
   * Keeps screen magnifier and pointer locator disabled
   * Enables `prefer-dark` color scheme
   * Sets `text-scaling-factor` to `1.25`
   * Sets `cursor-size` to `40` (`uint32 40`)
   * Enables Night Light at `3400K`
   * Installs `Tux-Cursor` into `~/.local/share/icons/Tux-Cursor` and sets it as the active `cursor-theme`

3. **Log out and log back in** once so existing windows and EVDI/DisplayLink displays pick up the refreshed cursor theme.

---

## Commands & Verification

* **Inspect current settings:**
  ```bash
  ./low_vision_evdi_tune.sh --info
  ```

* **Restore backed-up settings:**
  ```bash
  ./low_vision_evdi_tune.sh --restore
  ```

* **Verify cursor files:**
  ```bash
  ls -lh ~/.local/share/icons/Tux-Cursor/cursors
  ```

---

## Customizing Cursor Size

If `40px` feels slightly large or small on a specific monitor layout, adjust it anytime via `gsettings`:

```bash
gsettings set org.gnome.desktop.interface cursor-size 36
```
