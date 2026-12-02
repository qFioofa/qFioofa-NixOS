#!/usr/bin/env bash
T="@tmux@ -L screenlock -f @lockTmuxConf@"
# Fallback for the case where the alacritty client is SIGHUPed without tmux
# noticing the detach: always tear the dashboard down when this script exits.
cleanup() { $T kill-server 2>/dev/null || true; }
trap cleanup EXIT HUP INT TERM
$T kill-server 2>/dev/null || true

# The server is created detached, where tmux would otherwise use its 80x24
# default. That is too short for the right-hand stack below, so the last splits
# silently fail and their panes never appear. Seed the session with the real
# terminal size; the client attach resizes to the same value afterwards.
read -r rows cols < <(@stty@ size 2>/dev/null) || true
[ -n "$rows" ] && [ "$rows" -gt 0 ] || rows=24
[ -n "$cols" ] && [ "$cols" -gt 0 ] || cols=80

left=$($T   new-session   -d -x "$cols" -y "$rows" -P -F '#{pane_id}' -s lock "@activity@")
notifs=$($T split-window -h     -P -F '#{pane_id}' -t "$left"    -l 16% "@notifsPane@")
$T          split-window -v -b                     -t "$notifs"  -l 3   "@headerPane@"
$T          split-window -v -b                     -t "$notifs"  -l 3   "@clockPane@"
$T          split-window -v -b                     -t "$notifs"  -l 3   "@feedbackPane@"
$T          split-window -v -b                     -t "$notifs"  -l 8   "@calPane@"
$T          split-window -v -b                     -t "$notifs"  -l 3   "@statusPane@"
$T          split-window -v -b                     -t "$notifs"  -l 2   "@hwPane@"
$T          split-window -v -b                     -t "$notifs"  -l 5   "@sysPane@"
$T          split-window -v -b                     -t "$notifs"  -l 3   "@netPane@"
$T attach -t lock
$T kill-server 2>/dev/null || true
