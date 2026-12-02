#!/usr/bin/env bash
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/swaylock.lock"
@flock@ -n 9 || exit 0

: > "/run/user/$(@id@ -u)/lock-feedback" 2>/dev/null || true

# swaylock-plugin does not reliably kill its --command-each background when it
# exits. fd 9 stays open in the plugin for the whole lock, so a blocking flock
# on the same file returns exactly when the session is unlocked. Tear down the
# tmux dashboard then, even if the background terminal is still attached.
(
  exec 9>&-
  exec 8>"${XDG_RUNTIME_DIR:-/tmp}/swaylock.lock"
  @flock@ 8
  @tmux@ -L screenlock kill-server 2>/dev/null || true
) >/dev/null 2>&1 &

exec @swaylock@ \
  -f -k -F -e \
  --grace 2 --pointer-hysteresis 25 \
  --font "@font@" \
  --indicator-radius 0 --indicator-thickness 0 \
  @swaylockColors@ \
  --command-each "@lockBackground@"
