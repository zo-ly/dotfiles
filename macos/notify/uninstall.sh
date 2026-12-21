#!/bin/zsh
# Remove AutoFlow.app and the ~/.local/bin/notify link. Callers fall back to osascript afterwards.
app=$HOME/Applications/AutoFlow.app
if [[ -d $app ]]; then
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u $app
  rm -rf $app
fi
[[ -L $HOME/.local/bin/notify ]] && rm $HOME/.local/bin/notify
echo "AutoFlow removed"
