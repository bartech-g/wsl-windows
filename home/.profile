# ~/.profile: read by login shells.

if [ -n "$BASH_VERSION" ] && [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi

# .bashrc returns early in non-interactive shells, so set the user bin dirs here too.
for dir in "$HOME/bin" "$HOME/.local/bin"; do
  case ":$PATH:" in
  *":$dir:"*) ;;
  *) [ -d "$dir" ] && PATH="$dir:$PATH" ;;
  esac
done
unset dir
