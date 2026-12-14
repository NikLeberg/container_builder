#!/bin/sh

# Fail on nonzero return
set -e

# Synthesize a test design.
testDesign () {
    cmd="docker build --build-arg IMAGE_TAG=$1 --progress plain -f tests.dockerfile ."
    echo "Running command '$cmd'."
    $cmd 2>&1 | tee out.log

    if ! test $(grep -c "Test OK" out.log) -eq 2; then
        echo "VHDL test design could not be elaborated/synthesized."
        exit 1
    fi
}

testDesign $1
