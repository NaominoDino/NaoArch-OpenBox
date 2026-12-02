#!/bin/sh
openbox --config-file "$HOME/.config/openbox/rc.xml" &
sleep 1
if [ "$#" -gt 0 ]; then
	exec "$@"
else
	exec firefox
fi
#exec "${1:-$HOME/.local/bin/openbox-firefox}"
