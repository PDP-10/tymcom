#!/bin/bash

tar -jcvf current_sys.tar.bz2 tops10
cd archive_split
rm sys_split*
split -b 50M ../current_sys.tar.bz2 sys_split
cd ../
#rm current_sys.tar.bz2
#rm -rf tops10

