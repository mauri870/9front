#!/bin/sh
# Boot the diskless VM headless and wait until init starts /bin/rc, which
# is the last step before the profile starts rio.
set -u
cd "$(dirname "$0")/../.."
export USER="${USER:-$(id -un)}"
export QEMU_DISPLAY=none QEMU_MEM=2G QEMU_SMP=2

log=$(mktemp)
"$@" </dev/null >"$log" 2>&1 &
pid=$!

status=1
i=0
while [ $i -lt 240 ]; do
	if grep -q 'init: starting /bin/rc' "$log"; then
		status=0
		break
	fi
	kill -0 $pid 2>/dev/null || break
	sleep 1
	i=$((i + 1))
done

pkill -P $pid 2>/dev/null
kill $pid 2>/dev/null
wait $pid 2>/dev/null
cat "$log"
test $status -eq 0 && echo 'boot ok' || echo 'boot failed' >&2
exit $status
