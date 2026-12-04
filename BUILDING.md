The system, while primitive, is currently being built in the included TOPS-10 image.

The current steps are to:
- Boot TOPS-10 with the original pdp10 simulator for simh
- Type ^C and tell it `r opr`
-  Use `shutdown printer 0` and `set tape-drive mta0: unavailable` in OPR. Type in anything (or nothing) and use ^Z. Push or ^Z out of OPR. 
- Connect to the sim at port 2020 with either kermit or a telnet client
- Login to public/path:[,,m33]
- At the . prompt: `do @mon14.mic` to build the system
- Run filex to convert the .EXE to .SAV:
    - `run filex`
    - `mon14.sav/c=mon14.exe`.  Use ^C.
- Assign mta0 to the job (`assign mta0:`)
- `run magwrt` and tell it what it needs to know:
    - At `DO YOU WANT INSTRUCTIONS(Y OR N)?`, just tell it y or n
    -  Tell it to use mta0: with a density of 1600
    - At `WRITE MICROCODE OR FAKE IT(W OR F)?` tell it F.  simh does not use the real firmware.
    - At `LOADER FILENAME:`, tell it `KSTLOD.DMP`
    - Finally, at `MONITOR FILENAME:`, tell it to use `MON14.SAV`

This should produce a bootable tape image.
