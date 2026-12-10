#!/usr/bin/env bash
# Run a Gradle command, retrying with backoff when Maven Central rate-limits us.
#
#   scripts/gradle-retry.sh ./gradlew :26.4:build --stacktrace
#
# Shared CI runners regularly get "Received status code 429 from server: Too Many
# Requests" from repo.maven.apache.org while resolving the Kotlin plugin and the
# rest of the build classpath — the matrix starts a dozen jobs at once and they all
# cold-resolve the same POMs. It is transient and unrelated to the change under
# test, so retry with an exponential pause (20s, 40s, 80s, 160s); any other failure
# fails immediately with the original exit code and the full output.
set -u
cd "$(dirname "$0")/.."

LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

# Let Gradle itself retry throttled/failed HTTP downloads (429, 5xx, timeouts)
# instead of failing the task on the first response; the loop below is the outer
# safety net for when a whole resolution still fails.
gradle="$1"
shift
set -- "$gradle" \
    -Dorg.gradle.internal.repository.max.retries=20 \
    -Dorg.gradle.internal.repository.initial.backoff=3000 \
    "$@"

ATTEMPTS=5
attempt=1
while :; do
    "$@" 2>&1 | tee "$LOG"
    status="${PIPESTATUS[0]}"

    if [[ "$status" -eq 0 ]]; then
        exit 0
    fi

    if [[ "$attempt" -lt "$ATTEMPTS" ]] && grep -q "status code 429" "$LOG"; then
        delay=$(( 20 << (attempt - 1) ))
        echo "::warning title=Maven Central 429::rate-limited (attempt $attempt/$ATTEMPTS); retrying in ${delay}s"
        sleep "$delay"
        attempt=$(( attempt + 1 ))
        continue
    fi

    exit "$status"
done
