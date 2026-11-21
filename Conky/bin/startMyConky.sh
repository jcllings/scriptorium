#!/usr/bin/env bash
killall -q conky
conky --daemonize --pause=5 -c /home/jim/.config/conky/conky-logs.conf &
conky --daemonize --pause=5 &
conky --daemonize --pause=5 -c /home/jim/.config/conky/weather.conf &
