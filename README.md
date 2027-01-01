# [>_] SmileTermux

A clean and modular setup for building your Termux environment, with `pacman` as the package manager, and your preferred shell, tools, fonts, and configurations.
Designed to be minimal, reproducible, and easy to customize.

> Status: Stable, Tested

> [!IMPORTANT]
> I built this project for my personal use case. I am not accepting pull requests. See [CONTRIBUTING.md](CONTRIBUTING.md) for more info.

## 🔸 Requirements

- Termux on Android 7 or later.
- A supported architecture.
- Internet connection.

## 🔸 Structure

- `config/` - Installation configuration.
- `modules/` - Setup modules and installation scripts.
- `home/` - Home-directory configurations and dotfiles.
- `switch-to-pacman.sh` - APT-to-Pacman bootstrap migration utility.
- `install.sh` - Main installation entry point.

## 🔸 Installation

See [INSTALLATION.md](INSTALLATION.md) for installation guide and notes.

## 🔸 What does it do? (in order)

- **System setup:**
  - Varifies the pacman bootstrap and package manager.
  - Updates the system.
  - Installs and sets the default shell configured in `config/shell.txt` (`fish` by default).
  - Asks you to set a password for any remote access authentication.
  - Asks you to allow and set up the storage permission.
  - Creates common local directories for user-installed binaries
  and libraries.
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
    - `pkgferry` - Installs applications from public release pages (https://github.com/SmileLulz/pkgferry).
    - `runstash` - An easy to use script runner (https://github.com/SmileLulz/runstash).

## 🔸 Configuration

| File                  | Purpose                         |
| --------------------- | ------------------------------- |
| `config/packages.txt` | Package selection               |
| `config/shell.txt`    | Default shell                   |
| `config/font.txt`     | Font selection                  |
| `config/theme.txt`    | Terminal and application colors |

## 🔸 Shell aliases and functions

| Alias   | Command                                                           | Description                            |
| ------- | ----------------------------------------------------------------- | -------------------------------------- |
| `spkg`  | `pacman -Ss`                                                      | Search for packages                    |
| `ipkg`  | `pacman -S`                                                       | Install packages                       |
| `upkg`  | `pacman -Syu`                                                     | Update the system (packages)           |
| `uupkg` | `pacman -Syyu`                                                    | Update package mirrors and the system  |
| `rpkg`  | `pacman -Rns`                                                     | Remove packages                        |
| `ls`    | `eza -al --color=always --group-directories-first --icons=always` | Detailed eza listing                   |
| `la`    | `eza -a --color=always --group-directories-first --icons=always`  | Compact listing including hidden files |
| `ll`    | `eza -l --color=always --group-directories-first --icons=always`  | Detailed listing                       |
| `lt`    | `eza -aT --color=always --group-directories-first --icons=always` | Tree listing                           |
| `e`     | `micro`                                                           | Open Micro text editor                 |
| `r`     | `runstash`                                                        | Run scripts with runstash              |
| `mkcd`  | (It's a function that combines `mkdir -p` and `cd`)               | Create a directory and enter it        |

## 🔸 Environment variables

- `XDG_CONFIG_HOME` = `$HOME/.config`
- `XDG_DATA_HOME` = `$HOME/.local/share`
- `XDG_STATE_HOME` = `$HOME/.local/state`
- `XDG_CACHE_HOME` = `$HOME/.cache`
- `XDG_CONFIG_DIRS` = `$PREFIX/etc/xdg`
- `XDG_DATA_DIRS` = `$PREFIX/share`
- `EDITOR` = `micro`
- `VISUAL` = `$EDITOR`

## 🔸 `PATH` directories

- `~/.local/bin` = Common local binary directory
- `~/.local/lib` = Common local library directory

## 🔸 System information and greeter

Fastfetch provides system information. And a custom responsive renderer, fastfetch-box, displays system information inside a themed Unicode box.

## 🔸 License

[MIT](LICENSE)
