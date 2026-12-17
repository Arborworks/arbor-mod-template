#!/usr/bin/env bash
# Unit checks that need no game and no server: builds the mod, then runs test/**/*Test.java
# (plain main(), no JUnit). Needs a JDK 21 or newer (JAVA_HOME, or `java` on the PATH) and, the first
# time, network access for the pinned api jar.   scripts/unit-test.sh
set -euo pipefail
cd "$(dirname "$0")/.."
JBIN="${JAVA_HOME:+$JAVA_HOME/bin/}"
./gradlew --console=plain -q classes
api="$(./gradlew --console=plain -q printApiJar)"
out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
cp_="build/classes/java/main:$api"
"${JBIN}javac" -d "$out" -cp "$cp_" $(find test -name '*.java')
for t in $(cd test && find . -name '*Test.java' | sed 's|^\./||; s|\.java$||; s|/|.|g'); do
  "${JBIN}java" -cp "$out:$cp_" "$t"
done
