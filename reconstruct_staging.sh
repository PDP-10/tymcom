#!/bin/bash
# Stupidly simple script to reconstruct the current staging system.

cd archive_split
cat * > ../current_sys.tar.bz2
 
