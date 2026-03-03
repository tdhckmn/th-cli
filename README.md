# th

Personal dev CLI for React Native / Android / iOS workflows.

**Default location:** `$HOME/th-cli` (global, not tied to any project).

## Install

Add the `bin` directory to your PATH in `~/.zshrc` (or `.bashrc`):

```bash
export PATH="$HOME/th-cli/bin:$PATH"
alias c=th   # optional shortcut
```

Or symlink into a directory already on PATH (e.g. `~/.local/bin`):

```bash
ln -sf "$HOME/th-cli/bin/th" ~/.local/bin/th
```

Then run:

```bash
th --help
```

## Commands

| Group   | Subcommand           | Description |
|---------|----------------------|-------------|
| Clean   | `clean-dirs`         | Sweep Desktop, Downloads, Movies, Screenshots. Flags: `--old`, `--lotr` / `--harry` / `--cinderella`, `--hard`, `--quiet` |
|         | `clean-derived`      | Remove Xcode DerivedData |
|         | `clean-metro`        | Clear Metro/RN caches |
|         | `clean-watchman`     | Reset Watchman |
|         | `clean-gradle-daemon`| Stop Gradle daemon (run from repo with `android/gradlew`) |
| Android | `android-reverse`    | adb reverse tcp:8081 tcp:8081 (Metro) |
|         | `android-menu`      | Open dev menu |
|         | `android-emu`       | Start Android emulator |
|         | `android-devices`   | List ADB devices |
| iOS     | `ios-uninstall`     | Uninstall app from booted simulator |
|         | `ios-simulators`    | List iOS simulators |
| Fix     | `fix-secure-input`  | Find/kill process holding Secure Input (e.g. Logitech) |
|         | `fix-git-config`    | Set git user.name and user.email |
| Open    | `open-idea`         | Open IntelliJ IDEA |

## Env (optional)

- **TH_AVD** — Android AVD name (default: `Pixel_3a_API_34_extension_level_7_arm64-v8a`)
- **TH_IOS_APP_ID** — iOS app bundle ID for uninstall (default: `com.nerdwallet.dev.app`)

## Homebrew

You can publish a formula that installs `bin/th` into the prefix so users get `th` on PATH. Point the formula at a release tarball of this repo and use `bin.install "th"` (or `bin.install "bin/th" => "th"` as needed).
