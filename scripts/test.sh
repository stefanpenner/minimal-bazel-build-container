#!/usr/bin/env bash
set -e

# Run the hello binary and check output
# The binary is passed as the first argument or we can find it in the runfiles
OUTPUT=$($1)

if [[ "$OUTPUT" == "Hello from Bazel binary!" ]]; then
  echo "Test passed!!!"
  exit 0
else
  echo "Test failed! Got: $OUTPUT"
  exit 1
fi
