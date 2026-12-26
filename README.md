# Sinty Desktop Environment

A Wayland desktop environment written in [Foundation](https://github.com/mirkobrombin/foundation-lang)
on top of the labwc compositor. It provides the shell (panel, dock, overview,
workspaces, notifications, settings, spotlight and lock screen), the greeter and
a first-party set of applications, all built with the
[sit](https://github.com/singularityos-lab/sit) and
[libsinty](https://github.com/singularityos-lab/libsinty) toolkits.

## Install the packages

```sh
curl -fsSL https://singularityos-lab.github.io/packaging/install.sh | sudo sh
```

The script adds the signed repository for Arch Linux, Fedora, Nobara, openSUSE
Tumbleweed, Solus, Ubuntu or Void Linux and installs `singularity-desktop`. The
[packaging](https://github.com/singularityos-lab/packaging) repository also covers
Vanilla OS.

## Build and install

The build needs Git, Make and either podman or docker:

```sh
git clone https://github.com/singularityos-lab/singularity-desktop.git
cd singularity-desktop
make
sudo make install
```

`make` fetches the submodules, prepares a container with the compiler and every
build dependency, and leaves the result in `build/root`. `make install` copies it
to the system; set `DESTDIR` to copy it elsewhere. Log out and choose Sinty
in the login screen. `sudo make install-greeter` replaces the login screen with
the one of Sinty, which needs greetd.

The full build compiles more than sixty programs and takes several hours.
`APPS` selects how many applications to build:

| Command | Builds |
| --- | --- |
| `make APPS=system` | The desktop without applications |
| `make APPS=essential` | Adds Files, Edit, Leafs, Store, System Monitor, Disks and Help |
| `make APPS=core` | Adds the standard applications, such as Calculator, Photos and Calendar |
| `make` | Everything |

`make COMPONENTS="singularity-toolkit singularity-calculator"` builds only the
named components, listed in
[components.json](https://github.com/singularityos-lab/packaging/blob/main/build/components.json).
Applications need `singularity-toolkit` and `iride` built once in the same
`build` directory.

### Building without a container

`make native` runs the same build with the tools of the system. It needs the
Foundation SDK 1.7 or later, clang, lld, Meson, Ninja, Zig 0.16 and the
development packages listed in the
[Containerfile](https://github.com/singularityos-lab/packaging/blob/main/build/Containerfile).

## Runtime dependencies

| Used by | Libraries and services |
| --- | --- |
| Every program | glibc, GLib, libxkbcommon, libwayland-client, HarfBuzz, Fontconfig, FreeType, Vulkan loader, OpenSSL 3, libpng, libjpeg-turbo, libwebp, libtiff, zlib |
| Shell | libpulse, libudev, libxml2, PAM, libpeas 2 |
| Compositor | libdrm, Mesa (gbm, EGL, GLES), libinput, libseat, pixman, Cairo, Pango, librsvg, libxcb, Xwayland |
| Greeter and login interface | greetd, json-glib, Cairo, Pango, GdkPixbuf |
| Portal | PipeWire, xdg-desktop-portal |
| Keyring | libgcrypt, libsodium |
| Some applications | LittleCMS, libarchive, SANE, FUSE 3, GnuTLS |

The session uses systemd or elogind, NetworkManager, UPower, polkit and BlueZ over
D-Bus.
Qt applications follow the desktop colors through the settings portal when the Qt
`xdgdesktopportal` platform theme is installed.

## Fingerprint reader drivers

`make libfprint` builds [libfprint-TOD](https://gitlab.freedesktop.org/3v1n0/libfprint/-/tree/tod)
(libfprint with every open driver plus a plugin interface for manufacturer
drivers) and a matching libgusb, and `sudo make install-fprint` installs them to
`/opt/local/lib/fprint`.
This needs the libusb-1.0 and json-glib development files. A drop-in at
`/etc/systemd/system/fprintd.service.d/singularity-fprint.conf` makes the
system fprintd load this libfprint; nothing under `/usr` is replaced.

libfprint-TOD loads plugins from two directories:

| Directory | Owner |
| --- | --- |
| `/usr/lib/x86_64-linux-gnu/libfprint-2/tod-1` | Plugins shipped by the distribution |
| `/var/lib/singularity/fprint/tod-1` | Plugins installed from Settings |

Some manufacturer plugins look for their support library at a fixed path under
`/usr/lib`. Those libraries are kept in
`/var/lib/singularity/fprint/singularity-fprint-drivers`, which fprintd sees as
a system extension overlaid on `/usr` (`ExtensionDirectories=`), so read-only
systems keep working.

When a reader needs a manufacturer driver that Sinty knows about,
Settings > Users offers to install it. The driver is proprietary and is never
shipped with Sinty: `singularity-fprint-driver` downloads it from the
manufacturer's or distribution's own URL, checks it against a pinned SHA-256,
and only extracts the listed files. It accepts only the device IDs in its
built-in catalog.

To remove the integration and go back to the system libfprint:

```sh
sudo bash scripts/install-fprint.sh --uninstall
```

`--dry-run` shows what an install or uninstall would change.

## Configuration

Desktop preferences live in the `dev.sinty.desktop` GSettings schema (dark
mode, accent color, dock and workspace layout, developer mode, and more).

## Components

Every component has its own repository, included here as a submodule:

- Shell: `subprojects/singularity-shell`
- Session and login: `subprojects/singularity-session`, `subprojects/singularity-greeter`
- Compositor: `subprojects/labwc`
- Toolkits: `subprojects/sit`, `subprojects/libsinty`
- Portals: `subprojects/xdg-desktop-portal-singularity`
- Build and packages: `subprojects/packaging`
- Applications: the other `subprojects/singularity-*` repositories

`singularity-widgets` is not part of the build.

## Use of Generative AI
Some maintainers might use generative AI tools as assistants while working in Sinty Desktop, in the spirit of Open Source, I want to be transparent about how, specifically:

- Code comments and documentation
- Boilerplate and repetitive code
- Issue triage (spotting duplicates, outdated reports, grouping similar issues)

Tools vary between contributors (currently mostly Claude and Codex): each AI-assisted commit states the tool and model used in its `Assisted-by` trailer.

### What we don't use it for
Architecture, complex logic, the security and sandboxing model and user experience are designed and written by the maintainers, manually.

### Human review
Every line of generated code, documentation and comments are reviewed by a maintainer before it is merged.

Also, starting from the 10th Sep 2026, the following commit pattern must be used for contributions made with or helped with the AI:

```plain
feat: add support for X

Assisted-by: <tool>:<model-version>
AI-Scope: what the AI generated in this commit, and the prompt used (or a short summary of it)
```

Trivial completions (single lines, renames, formatting) don't need to be marked.

Not following this layout will lead to a closed Pull Request.

Coding agents must also follow [AGENTS.md](AGENTS.md) before changing files,
creating commits, or opening pull requests.

## License

GPL-3.0 - see [LICENSE](LICENSE).
