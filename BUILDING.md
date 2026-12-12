# Building

## Using TOPS-10 to create the boot tape

The system, while primitive, is currently being built in the included TOPS-10 image.

The current steps are to:
- Boot TOPS-10 with the original pdp10 simulator for simh
- Type ^C and tell it `r opr`
-  Use `shutdown printer 0` and `set tape-drive mta0: unavailable` in OPR. Type in anything (or nothing) and use ^Z. Push or ^Z out of OPR. 
- Connect to the sim using the address 127.0.0.1 or localhost at port 2020 with either kermit or a telnet client.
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

### Using PIP to produce a copy of the monitor onto a tape image

At this point, use PIP to make a copy of the monitor onto a new tape image (in my build, this is called moncopy.tap).  This will be used after the TITO restore to create a (somewhat) working version of the monitor onto the Tymcom disks.  ***Warning:*** This is not the same as the magwrt image!    Do not use magwrt.tap for this purpose!

But, the instructions are this:

In simh:

1.  Attach a new image to the TU device using `attach tu0 tapes/moncopy.tap` after interrupting the simulator with ^e.

2. If needed, reassign the tape drive.

3. Next, run PIP:

   1. ```
      . r pip
      ```

4. Copy mon14.sav to the new tape image within PIP.

   1. ```
      *mta0:/i=mon14.sav
      ```

^C out of PIP and enter opr on the CTY.  Tell the opr to `set ksys +0:01` since `set ksys now` doesn't work.  Wait for `Timesharing is over!`, exit opr and sign out.  Then,   tell the fe to stop and quit simh.



### Using Kermit

Kermit may be used to upload data in and download data out of the simulator.

At the host side, while using the raw-socket option:

```
SET PROTOCOL KERMIT
SET WINDOW 1
SET RECEIVE PACKET-LENGTH 90
SET SEND PACKET-LENGTH 90
SET BLOCK-CHECK 1
SET FILE TYPE TEXT or SET FILE TYPE BINARY
```
Use the send and receive commands like in Kermit-10--except you may need to pass the `/save-as: foo.bar` switch

On the simulator side:
```
    .r kermit
    Kermit-10> set file byte-size 36
    Kermit-10> SET SEND PACKET-LENGTH 90
    Kermit-10> SET RECEIVE PACKET-LENGTH 90
    Either:
    Kermit-10> send/receive foo.bar
    OR
    Kermit-10> server 
````

## Starting the Boot Tape

There are a few files that are set up already, like with the TOPS-10 configuration.  The only working one currently is tym-tape.ini.  This brings up the built monitor we created in TOPS-10.  The command `deposit 24 4` in the simh ini brings up ONCE, the program that can be used to intialize and initiate the system by hand.  If you want to format the already formatted packs, remove them from the disks/ directory.  These are the test*.rm03 files.

The order doesn't exactly matter here, so either `FILES` or `CONSOLE` at `ONCE>` will tell the system what it needs to do.  But, both *need* to be entered in order for the system to start properly.  ONCE here behaves differently than its TOPS-10 counterpart, so the `HELP` command may be useful.

So, within the FILES dialogue:

1. At `Are you sure you want to do this?` type in `y`.  Go to step 4 if already done or you didn't delete the packs.
2. If the packs aren't formatted, it will complain about the HOM blocks on both packs, as shown in the log. This is expected.  Type `y` at every question it brings up.  What this does is this:
   1. Generate the HOM blocks on the packs.
   2. Write the BAT blocks, too.
3. `define` the structures.
   1. Type in `rma0<cr>` and `rma1<cr><cr>`.
   2. At the first `ZERO UNIT ID NEEDED` message, type in `dskb00`.  Unlike TOPS-10, these have to be dskb*nn*.
   3. At the second one, type in `dskb01`.  The disks are now defined as the system structures.
4. `refresh` the packs.  This deletes the files on the pack, creating blank packs.
5. Tell it `GO` when done.
6. Type in `CONSOLE` and then `MANUAL`.  This prevents the output going to nowhere, from what I can tell.
7. At the login, type in ^Z L.  It drops to a `!` prompt.

<<<<<<< Updated upstream
What fails:

GET MTA0: TITO.
=======
## Running TITO

```
!get mta0: tito
TITO setup

!save sys:tito (or save (sys)tito)

```

1. Attach a saveset image from 169270.

   1. These, in my build, are saveset1.tap and saveset2.tap. 

2. So: 

   ````
   !r tito
   
   TITO (V16.3) HERE AT 22:58 10-DEC-98
   SYSTEM X14-P035/E02
   DEVICE: 
   Simulation stopped, PC: 000001 (AOJA 0,1)
   sim> at tu ../169270/
   ../169270/saveset1.tape ../169270/saveset2.tape ../169270/xaa          
   sim> at tu ../169270/saveset1.tape 
   %SIM-INFO: TU0: Tape Image '../169270/saveset1.tape' scanned as SIMH format
   %SIM-INFO: contains 27379800 bytes of tape data (3505 records, 11 tapemarks)
   %SIM-INFO: A potentially unreasonable number of record sizes(453) vs tape marks (11) have been found
   %SIM-INFO: The tape format (SIMH) might not be correct for the '../169270/saveset1.tape' tape image
   sim> c
   mta0:
   TRACKS: 9
   DENSITY(1600,800): 1600
   TAPE NOT WRITE PROTECTED
   
   *restore all
   INPUT TAPE POS RANGE: 301-e
   ...
   
   ````

3. Attach saveset2.

   1. ```
      MOUNT NEXT TAPE
      CONTINUE ON DEVICE: 
      Simulation stopped, PC: 000001 (AOJA 0,1)
      sim> at tu ../169270/saveset2.tape
      %SIM-INFO: TU0: Tape Image '../169270/saveset2.tape' scanned as SIMH format
      %SIM-INFO: contains 35902770 bytes of tape data (4587 records, 61 tapemarks)
      %SIM-INFO: A potentially unreasonable number of record sizes(700) vs tape marks (61) have been found
      %SIM-INFO: The tape format (SIMH) might not be correct for the '../169270/saveset2.tape' tape image
      sim> c
      mta0:
      INPUT TAPE POS RANGE: 301-e
      ....
      LOGICAL EOT--NO SAVE SETS FOLLOW.
      
      TOTAL 1970 FILES PROCESSED.
      
      *
      ```



## Next steps

1. Attach the tape image with the copy of the monitor on it.
2. Now, use gfd to change to the (sys) directory: `gfd (sys)`
3. Next, use PIP to copy the SAV file onto disk: 
```
! r pip	
* mon.14.sav_mta0:/i
```

4. Since this is based on the CUSP from the late 60s, the transfer operator is different than the one for 7.03.

   1. This is the _ we see instead of the =.

5. Terminate PIP

6. Next, to write the frontend so the disk can be made bootable:

   1. ```
      ! gfd (ks2020)
      ! run kefefs
      ...copy all the default answers
      ```

## TODO

- [ ] Figure out what ACCESS and SETOP in (sys) do exactly
- [ ] Try to update the LUD so we can log in with new users and delete old ones.
- [ ] Generate the monitor within the system
- [ ] Clean up the old data and make new tapes that won't be as encumbered.

The example session is:

```
X14, hardware *B*, KS-4257, base 6760, X14-P035/E02, 6-3-92, M02654


ONCE>console

  Console selected.
  Please type GO, FULL, MANUAL or READONLY to bring up the system.

ONCE>files

FILES    Enter the FILES dialogue.  This is the subsystem of ONCE
         which is normally used ONLY for restructuring or repairing
         the disk file system.  The commands in this subsystem could
         damage the file system if they are used incorrectly.  If you
         are NOT sure of what you are doing, DO NOT enter this section.

Are you SURE you want to do this? y

Highest memory address is 3,,777777

Entering the FILES dialogue...
  Type "GO" to return to ONCE.

Checking all units on disk controller - reading UNIT ID from HOME pages.RMA0 FIR
ST HOM PAGE CONSISTENCY ERROR
RMA0 SECOND HOM PAGE CONSISTENCY ERROR

 RMA0:            RMA1 FIRST HOM PAGE CONSISTENCY ERROR
RMA1 SECOND HOM PAGE CONSISTENCY ERROR
 RMA1:             RMA2:-offline-    RMA3:-offline-   
 RMA4:-offline-    RMA5:-offline-    RMA6:-offline-    RMA7:-offline-   


?NO SYSTEM STRUCTURE
RMA0 FIRST BAT PAGE CONSISTENCY ERROR
RMA0 SECOND BAT PAGE CONSISTENCY ERROR

Do you want to initialize the BAT pages on this UNIT?
y

THIS is not normally done, are you SURE?
y
RMA1 FIRST BAT PAGE CONSISTENCY ERROR
RMA1 SECOND BAT PAGE CONSISTENCY ERROR

Do you want to initialize the BAT pages on this UNIT?
y

THIS is not normally done, are you SURE?
y

  Type "HELP" for a list of options.

FILES* define

DEFINE  Define a NEW structure for DSKB.
        Create a completely new system structure.

Are you SURE you want to do this? y
Type names of physical units in STR, extra CR when done
rma0
rma1

RMA0

ZERO UNIT ID - NEW ID NEEDED
dskb00
RMA1

ZERO UNIT ID - NEW ID NEEDED
dskb01

FILES* refresh

REFRESH Refresh the structure.
        Delete all files on the system and start over
        with a "FRESH" disk.

Are you SURE you want to do this? y
Enter date as MM-DD-YYYY 12-10-1998
Enter time as HHMM 0856

Checking all units on disk controller - reading UNIT ID from HOME pages.
 RMA0:DSKB00=B0    RMA1:DSKB01=B1   


Checking all units on disk controller - reading UNIT ID from HOME pages.
 RMA0:DSKB00=B0    RMA1:DSKB01=B1   


FILES* go

Leaving the FILES dialogue...
ONCE>manual

Highest memory address is 3,,777777

Checking all units on disk controller - reading UNIT ID from HOME pages.
 RMA0:DSKB00=B0    RMA1:DSKB01=B1   

1024K of memory online.
To automatically login, login over shut.
X14, hardware *B*, KS-4257, base 6760, X14-P035/E02, 6-3-92, M02654


Type CTRL-Z ? for help

please log in: 
```

