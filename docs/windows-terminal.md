# Windows Terminal: font and Tokyo Night

Windows 11 includes Windows Terminal. On Windows 10, install it from the Microsoft Store.

## 1. Install the font

The prompt and file icons need a Nerd Font.

1. Download **FiraCode Nerd Font** from [nerdfonts.com](https://www.nerdfonts.com/font-downloads).
2. Unzip it, select the `.ttf` files, right-click and choose **Install**.
3. Restart Windows Terminal.

## 2. Add the color scheme

1. In Windows Terminal, press `Ctrl+Shift+,` to open `settings.json`.
2. Find the `"schemes"` list and paste in the contents of [`windows/tokyo-night.json`](../windows/tokyo-night.json). Separate it from other schemes with a comma.
3. Find `"defaults"` inside `"profiles"` and set:

```json
"defaults": {
    "colorScheme": "Tokyo Night",
    "cursorShape": "filledBox",
    "font": {
        "face": "FiraCode Nerd Font",
        "size": 10
    }
}
```

Save the file. The colors change right away.

## 3. Open Debian by default (optional)

Go to **Settings > Startup > Default profile**, choose **Debian** and save.

## If icons show as boxes

The font name must be exactly `FiraCode Nerd Font`. If it is, restart Windows Terminal.

## Debian without Windows

Copy the `.ttf` files to `~/.local/share/fonts`, run `fc-cache -f` (from the `fontconfig` package), and choose the font in your terminal's settings. The hex colors in `tokyo-night.json` work in any terminal.
