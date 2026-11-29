#!/bin/sh
# One-command local verification for las_spot.
# Builds the library, builds the AUnit + E2E suite, runs it.
# Same steps the CI `test` job runs.
set -eu

if [ -z "${ALIRE:-}" ]; then
    # shellcheck disable=SC1091
    eval "$(alr printenv)"
fi

alr build

cd tests
alr build
./bin/runner

cd ../examples
alr build
./bin/las_info ../fuzz/seeds/huge_count.las > /dev/null
