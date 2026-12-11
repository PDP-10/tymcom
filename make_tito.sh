#!/bin/sh

dd if=/dev/zero of=zero bs=5 count=4
dd if=/dev/zero of=padding bs=5 count=7967

cat36 -B128 -Wascii -Xtape zero tito.sav padding > tito.tap
rm zero padding
