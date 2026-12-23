# VS Code

## With WSL

Install VS Code on **Windows**, not inside Debian.

1. Download it from [code.visualstudio.com](https://code.visualstudio.com/) and keep **Add to PATH** ticked.
2. Install the extensions. In PowerShell:

```powershell
$list = "https://raw.githubusercontent.com/bartech-g/wsl-windows/main/vscode/extensions.txt"
(Invoke-RestMethod $list) -split "\s+" | Where-Object { $_ } | ForEach-Object { code --install-extension $_ }
```

3. In VS Code, press `Ctrl+Shift+P`, run **Preferences: Open User Settings (JSON)**, and paste in [`vscode/settings.json`](../vscode/settings.json). This replaces your current settings, so copy them somewhere first if you want to keep them.
4. In a new Debian terminal, open a project:

```bash
cd ~/my-project
code .
```

The bottom-left corner should show **WSL: Debian**.

5. Some extensions also have to be installed inside Debian. Press `Ctrl+Shift+P` and run **Remote: Install Local Extensions in 'WSL: Debian'**, then select them all.

The settings use FiraCode Nerd Font. See the [Windows Terminal guide](windows-terminal.md#1-install-the-font) to install it.

## Debian without Windows

Download the `.deb` from [code.visualstudio.com](https://code.visualstudio.com/), then:

```bash
sudo apt install ~/Downloads/code_*.deb
xargs -n 1 code --install-extension < ~/dotfiles/vscode/extensions.txt
mkdir -p ~/.config/Code/User
cp ~/dotfiles/vscode/settings.json ~/.config/Code/User/settings.json
```

The last command overwrites any settings you already have.

## Save your changes back to the repo

VS Code settings are copied, not linked. After changing them in WSL, run:

```bash
cp /mnt/c/Users/<you>/AppData/Roaming/Code/User/settings.json ~/dotfiles/vscode/settings.json
```

Check `git diff` for secrets before you commit.

If you already use VS Code's Settings Sync, you can skip the settings and extension steps.
