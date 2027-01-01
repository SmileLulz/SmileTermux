# [>_] Installation

Installation guide.

> [!CAUTION]
> Requires a fresh Termux installation.

## 🔸 Existing APT installation

If you're currently using the default APT bootstrap, switch to the Pacman bootstrap first. Guide below.

Install the migration requirements:

```bash
pkg install git jq
```

Clone the repository:

```bash
git clone https://github.com/SmileLulz/SmileTermux.git
cd SmileTermux
```

Prepare the migration:

```bash
./switch-to-pacman.sh
```

The script downloads the appropriate Pacman bootstrap, verifies its SHA-256 digest, and prepares the migration.

Follow the instructions printed by the script:

1. Close all other Termux sessions.
2. Open Termux Failsafe session.
3. Execute the generated finalization command.
4. Confirm the migration.
5. Close Failsafe and reopen Termux normally.

The new bootstrap performs its second-stage initialization during the first normal startup.

After initialization, verify Pacman:

```bash
pacman --version
pacman -Syyu
```

**Migration notice:** Switching bootstraps replaces the existing `$PREFIX`. Installed packages and system configuration are lost. Your `$HOME` directory is preserved.

## 🔸 Install SmileTermux (on existing Pacman installation)

Clone the repository:

```bash
git clone https://github.com/SmileLulz/SmileTermux.git
cd SmileTermux
```

Display help:

```bash
./install.sh --help
```

Run the installer:

```bash
./install.sh  # or ./install.sh all
```

## 🔸 Installation modules

Run all modules (Recommended for fresh install):

```bash
./install.sh
```

Run an individual module:

```bash
./install.sh [module]
```

## 🔸 Available modules:

| Module            | Description                            |
| ----------------- | -------------------------------------- |
| `all`             | Run all modules (default)              |
| `system`          | System update and configuration        |
| `packages`        | Install configured packages            |
| `dotfiles`        | Deploy home configurations             |
| `fish-plugins`    | Install/update Fisher and Fish plugins |
| `external-assets` | Install external assets                |
| `font`            | Install configured font                |
| `theme`           | Apply configured theme                 |
| `binaries`        | Install custom binaries                |

> [!NOTE]
> During system update and dotfiles deployment, Termux may ask you to override some config files. In that case, if you're running the installer on fresh Termux installation or you didn't edit those files manually to your liking - just say yes, to all.
