#!/usr/bin/env bash
# Proves the mod on a real 26.3 server. SKIPPED (exit 0) when no server jar is given, so a fresh clone
# and CI without game files stay green.
#
#   JAVA_HOME=<jdk 25> MC_SERVER_JAR=<official 26.3 server.jar> ARBOR_DIST=<unzipped arbor-0.8.0.zip> \
#     [ARBOR_EULA_FILE=<an eula.txt you accepted>] [ARBOR_PORT=25565] scripts/run-server-test.sh
#
# The server runs in a fresh temporary folder (deleted afterwards), on 127.0.0.1 in offline mode, and is
# stopped by its own PID. The EULA is only copied from a file you accepted yourself; this script never accepts it.
set -euo pipefail
cd "$(dirname "$0")/.."
HERE="$PWD"
if [ -z "${MC_SERVER_JAR:-}" ] || [ ! -f "$MC_SERVER_JAR" ]; then
  echo "skipped: no server jar (set MC_SERVER_JAR to the official 26.3 server.jar)"; exit 0
fi
: "${JAVA_HOME:?set JAVA_HOME to a JDK 25}"
: "${ARBOR_DIST:?set ARBOR_DIST to the unzipped arbor-<version>.zip}"
[ -x "$ARBOR_DIST/start-server.sh" ] || { echo "no start-server.sh in $ARBOR_DIST" >&2; exit 1; }
EULA="${ARBOR_EULA_FILE:-}"
{ [ -n "$EULA" ] && grep -q '^eula=true' "$EULA"; } || { echo "set ARBOR_EULA_FILE to an eula.txt with eula=true that you accepted" >&2; exit 1; }
PORT="${ARBOR_PORT:-25565}"
./gradlew --console=plain -q jar
JAR="$(ls "$HERE"/build/libs/*.jar | head -1)"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/mymod-server.XXXXXX")"
PID=""
cleanup() {
  [ -z "$PID" ] || { kill "$PID" 2>/dev/null || true; wait "$PID" 2>/dev/null || true; }
  exec 3>&- 2>/dev/null || true
  rm -rf "$WORK"
}
trap cleanup EXIT
cp -r "$ARBOR_DIST"/. "$WORK"/
cp "$EULA" "$WORK/eula.txt"
mkdir -p "$WORK/mods"; rm -f "$WORK"/mods/*.jar
cp "$JAR" "$WORK/mods/"
printf 'server-ip=127.0.0.1\nserver-port=%s\nonline-mode=false\n' "$PORT" > "$WORK/server.properties"
cd "$WORK"
mkfifo console.in
MC_SERVER_JAR="$MC_SERVER_JAR" ./start-server.sh < console.in > console.log 2>&1 &
PID=$!      # start-server.sh execs java, so this is the server's own PID
exec 3> console.in
wait_for() { # text seconds: waits until console.log has the text
  for _ in $(seq 1 "$2"); do grep -qF -- "$1" console.log && return 0; sleep 1; done
  echo "missing in the server log: $1" >&2; tail -30 console.log >&2; exit 1
}
wait_for 'Done (' 240
echo arbor >&3
wait_for 'mod(s) loaded:' 30
grep -F 'mod(s) loaded:' console.log | grep -q 'my-mod' || { echo "my-mod is not loaded" >&2; exit 1; }
echo 'hello Tester' >&3
wait_for 'Welcome, Tester!' 30
[ -f config/my-mod.properties ] && grep -q '^greeting=Welcome' config/my-mod.properties \
  || { echo "no config/my-mod.properties with greeting=Welcome" >&2; exit 1; }
echo stop >&3
wait "$PID" || true; PID=""
echo "server test: PASS"
