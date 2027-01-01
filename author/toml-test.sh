#!/bin/sh
# Runs toml-test (https://github.com/toml-lang/toml-test) against TOML::Parser
# for the valid documents of TOML 1.1.
#
# The tests listed in author/toml-test-known-failures.txt are expected to
# fail. The run fails when any other test fails, and also when a listed test
# passes, so remove a test from the list when it is fixed.
#
# Needs toml-test in PATH:
#   go install github.com/toml-lang/toml-test/v2/cmd/toml-test@v2.2.0
set -eu
cd "$(dirname "$0")/.."

skip=$(grep -v -e '^#' -e '^$' author/toml-test-known-failures.txt | paste -sd, - || true)
set -- -toml 1.1 -color never -run 'valid/*,valid/*/*' -decoder "perl -Ilib author/toml-test-decoder.pl"
if [ -n "$skip" ]; then
    set -- "$@" -skip "$skip" -skip-must-err
fi
exec toml-test test "$@"
