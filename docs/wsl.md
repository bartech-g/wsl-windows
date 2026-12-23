# Install WSL with Debian or Ubuntu

WSL runs Linux inside Windows. You need Windows 11, or Windows 10 version 2004 or newer.

## 1. Turn on WSL and install Linux

Right-click Start, open **Terminal (Admin)** or **PowerShell (Admin)**, and run one of these:

```powershell
wsl --install -d Debian
```

```powershell
wsl --install -d Ubuntu
```

This turns on the Windows features WSL needs and downloads Linux. Restart Windows if it asks you to.

`install.sh` in this repo only supports Debian. Pick Ubuntu only if you plan to set it up yourself.

To see every version you can install, run `wsl --list --online`.

## 2. Start it

Open **Debian** from the Start menu, or run:

```powershell
wsl -d Debian
```

The first start asks for a Linux username and password. Nothing appears while you type the password; that is normal. You will need it for `sudo`.

## 3. Copy the WSL settings (optional)

[`windows/wslconfig`](../windows/wslconfig) turns on mirrored networking, so Windows and Linux share `localhost` and your network address. It needs Windows 11 22H2 or newer.

Save it as `C:\Users\<you>\.wslconfig`, with the leading dot and no `.txt` ending. Then close your Linux terminals and run `wsl --shutdown` in PowerShell to apply it.

Now follow the [quick start](../README.md#quick-start).

## Useful commands

Run these in PowerShell:

| Command | What it does |
| --- | --- |
| `wsl -l -v` | List installed systems and their WSL version |
| `wsl --set-default Debian` | Make Debian the default |
| `wsl --update` | Update WSL |
| `wsl --shutdown` | Stop all Linux systems |
| `wsl --export Debian debian.tar` | Back up Debian to a file |

`wsl --unregister Debian` deletes that system **and all its files**. Back up first.

## If it does not work

- **Virtualization error:** turn on virtualization (Intel VT-x or AMD-V/SVM) in your PC's BIOS/UEFI settings.
- **It shows version 1:** run `wsl --set-version Debian 2`.
- **`wsl --install` only shows help text:** WSL is already on. Run `wsl --list --online`, then `wsl --install -d Debian`.

Keep projects in the Linux home folder (`~`), not under `/mnt/c`. File access there is much slower.
