#!/bin/sh
# Start a clean container for one simulated-user run and print the brief for the agent.
#   sh run.sh <medomni version> [<folder holding the wheel, for a version not on PyPI>]
set -eu
version=${1:?give the MedOmni version to test, such as 0.3.3}
wheels=${2:-}
scenario=${SCENARIO:-1}
here=$(cd "$(dirname "$0")" && pwd)
name="medomni-simulated-user-s$scenario-$(date +%s)"
set -- docker run -d --name "$name" -e MEDOMNI_TEST_VERSION="$version"
if [ -n "$wheels" ]; then
  set -- "$@" -v "$(cd "$wheels" && pwd)":/wheels:ro -e PIP_FIND_LINKS=/wheels -e PIP_PRE=1
fi
"$@" python:3.11-slim sh -c 'useradd -m user && exec su user -c "sleep infinity"' >/dev/null
brief=$(ls "$here"/scenarios/"$scenario"-*.md)
cat <<EOF
Container: $name    (run a command in it: docker exec -u user -w /home/user $name sh -lc '<command>')
MedOmni version under test: $version
Scenario: $brief
Log to fill in: $here/logs/$version/scenario-$scenario.md  (copy friction-log.md)
When the run is over: docker rm -f $name
EOF
