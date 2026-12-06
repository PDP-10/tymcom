#!/bin/bash

cd archive_split
rm sys_split*
tar -jcf current_sys.tar.bz2 ../tops10
split -b 50M current_sys.tar.bz2 sys_split
rm current_sys.tar.bz2
cd ../
rm -rf tops10

