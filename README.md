# Standalone Linux Ephinea Launcher

**Unofficial fan project. Not made, endorsed or supported by Ephinea or Sega. Phantasy Star Online is a trademark of Sega.**

An unofficial, native Linux launcher for Phantasy Star Online Blue Burst on the
[Ephinea](https://ephinea.pioneer2.net) private server. It installs, updates and
starts the game without the Windows launcher.

![Main menu](screenshots/main.png)

## What it does

- Installs the game into a folder you choose, using Ephinea's official installer
- Downloads what it needs: a fixed GE-Proton version and umu-launcher, both checked against known checksums
- Always runs the game through that GE-Proton version, and confirms it while the game is running
- Updates the game with Ephinea's own updater, in the background
- Changes the common display and sound settings

It uses GE-Proton11-19 on purpose instead of the newest version.

| Installing | Display settings |
|---|---|
| ![Installing](screenshots/install.png) | ![Display settings](screenshots/display.png) |

## Use

Download `Ephinea_Launcher-x86_64.AppImage` from the
[latest release](https://github.com/Jacob7122/standalone-linux-ephinea-launcher/releases/latest),
make it executable and double-click it, or:

```sh
chmod +x Ephinea_Launcher-x86_64.AppImage
./Ephinea_Launcher-x86_64.AppImage
```

It needs a 64-bit Intel or AMD PC with a Vulkan graphics driver. Python and GTK 4 are inside.
After installing the game it adds itself to the applications menu.

<details><summary>Run it from the source instead</summary>

`./ephinea-launcher` needs Python 3.12 or newer with GTK 4, PyGObject and pycairo:

| Distribution | Command |
|---|---|
| Arch, CachyOS | `sudo pacman -S --needed python-gobject python-cairo gtk4` |
| Fedora | `sudo dnf install python3-gobject python3-cairo gtk4` |
| Ubuntu, Debian | `sudo apt install python3-gi python3-gi-cairo gir1.2-gtk-4.0` |

`appimage/build.sh` builds the AppImage.
</details>

If you already have the game, choose **Use Existing Game**. Adding `--help`
lists the commands that work without the window.

You need an [Ephinea account](https://ephinea.pioneer2.net/register) to play.

## Good to know

- The game folder contains your saved login. Don't share it.
- To try another GE-Proton version, set `EPHINEA_PROTON` to its folder.
- `helper/patch.c` is the small Windows program that runs Ephinea's updater without a window.
  It is already inside `ephinea-launcher`; `helper/build.sh` rebuilds it.

No game files are included.

## License

[MIT](LICENSE), for this launcher only. The game and its artwork belong to their owners.
