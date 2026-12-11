#!/bin/sh

cat36 -Woct -Xascii < padding.oct > padding1
dd if=/dev/zero of=padding2 bs=5 count=7967

cat36 -B128 -Wascii -Xtape padding1 tito.sav padding2 > tito.tap
rm padding[12]
