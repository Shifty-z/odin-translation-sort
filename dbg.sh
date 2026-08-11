#!/bin/sh

# Execute by using `sh dbg.sh`.
# Builds an executable, then runs the executable passing the specified
# XML file as an argument via `-file`.

odin build .

./odin-translation-sort -file:YOUR_FILE.xml
