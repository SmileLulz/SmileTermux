# [>_] SmileTermux

A clean and modular setup for building your Termux environment with your preferred shell, tools, fonts, and configurations.
Designed to be minimal, reproducible, and easy to customize.

> Status: Experimental

> [!IMPORTANT]
> I built this project for my personal use case. I am not accepting pull requests. See [CONTRIBUTING.md](CONTRIBUTING.md) for more info.

## 🔸 Structure

- `config/` - Installation configuration.
- `modules/` - Setup modules and installation scripts.
- `home/` - Home-directory configurations and dotfiles.
- `install.sh` - Main installation entry point.

## 🔸 Installation

It is **highly recommended** to install in a fresh Termux installation.

Install requirements:

```bash
pkg update && pkg upgrade
pkg --no-install-recommends git
```

Clone the repository and enter it:

```bash
git clone https://github.com/SmileLulz/smile-termux.git
cd smile-termux
```

Install:

```bash
./install.sh
```

> During system update, Termux may ask you to override some config files. In that case, if you're running the installer on fresh Termux installation or you didn't edit those files manually to your liking - just say yes (`Y` or `y`) to all.

## 🔸 What does it do?

- **System setup:**
  - Asks you to select a package mirror.
  - Updates the mirror and packages.
  - Sets `--no-install-recommends` by default in apt/pkg.
  - Configures APT UI.
  - Installs and sets the default shell (configurable in `config/shell.txt`, `fish` by default).
  - Asks you to set a password for any remote access authentications.
  - Asks you to allow and set up the storage permission.
  - Creates common local directories for user-installed binaries and libraries (also added in `PATH`).
- **Packages:**
  - Install packages listed/configured in `config/packages.txt` (**essential** packages must remain, you add more, but don't remove any).
- **Home directory files (aka dotfiles / config files):**
  - Deploys all files from `home/` to Termux's `$HOME`. Asks for overrides if there are any conflicts (it is recommended to say yes (`y`) to all, but you should also review by yourself; obviously).
- **Fish shell plugins:**
  - Installs `fisher` and `pure` plugin for `fish` shell.
- **External assets:**
  - There are no external assets configured to download or install yet.
- **Font:**
  - Installs font configured in `config/font.txt`.
- **Theme:**
  - Applies the palette configured in `config/theme.txt`.
  - Generates application-specific configurations for Termux, Fish/Pure, Micro, and Fastfetch (fastfetch-box).
- **External binaries:**
  - Installs external binaries in `~/.local/bin` (available in `PATH`):
    - `runstash` - An easy to use script runner (https://github.com/SmileLulz/runstash).

### Shell aliases and functions

- `upg` = `pkg update && pkg upgrade`
- `ls` = Detailed eza listing (including hidden files)
- `la` = All files, compact listing
- `ll` = Detailed eza listing
- `lt` = Tree listing
- `e` = `micro` (text editor)
- `r` = `runstash` (script runner)
- `mkcd` = Create directory and enter it

### Environment variables

- `XDG_CONFIG_HOME` = `$HOME/.config`
- `XDG_DATA_HOME` = `$HOME/.local/share`
- `XDG_STATE_HOME` = `$HOME/.local/state`
- `XDG_CACHE_HOME` = `$HOME/.cache`
- `XDG_CONFIG_DIRS` = `$PREFIX/etc/xdg`
- `XDG_DATA_DIRS` = `$PREFIX/share`
- `EDITOR` = `micro`
- `VISUAL` = `$EDITOR`

### `PATH` directories

- `~/.local/bin` - Common local bin directory
- `~/.local/lib` - Common local lib directory

### System information and greeter

System information are provided by `fastfetch`, and the greeter is a custom script placed in `~/.local/lib` called `fastfetch-box`.

## 🔸 License

[GNU General Public License v3.0 only.](LICENSE).
