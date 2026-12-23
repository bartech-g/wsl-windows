# Create an SSH key and add it to GitHub

An SSH key lets you push to GitHub without typing a password. Make a new key on each computer instead of copying one around.

## 1. Check for an existing key

```bash
ls ~/.ssh/*.pub
```

If `id_ed25519.pub` is listed, you already have one. Skip to step 3.

## 2. Create the key

```bash
ssh-keygen -t ed25519 -C "you@example.com"
```

Press Enter to accept the default location, then choose a passphrase. It protects the key if someone gets your files.

You now have two files:

- `~/.ssh/id_ed25519`: the private key. **Never share or commit it.**
- `~/.ssh/id_ed25519.pub`: the public key. This one goes to GitHub.

## 3. Load the key

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

The agent remembers your passphrase for this terminal only. In a new terminal, run both lines again, or type the passphrase when asked.

## 4. Add it to GitHub

Print the public key and copy the whole line:

```bash
cat ~/.ssh/id_ed25519.pub
```

Open [github.com/settings/ssh/new](https://github.com/settings/ssh/new), give it a name such as `Debian WSL`, paste the key and save.

## 5. Test it

```bash
ssh -T git@github.com
```

The first time, SSH shows GitHub's fingerprint. Check it against [GitHub's published fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints), then type `yes`.

Success looks like `Hi <username>! You've successfully authenticated`.

## 6. Switch this repo to SSH

You cloned it over HTTPS, so switch it before pushing:

```bash
git -C ~/dotfiles remote set-url origin git@github.com:bartech-g/wsl-windows.git
```

## If you get "Permission denied (publickey)"

- `ssh-add -l` should list your key. If not, repeat step 3.
- If SSH complains about permissions, run `chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_ed25519`.
