#!/bin/sh

# How do I run this?
#   - Execute by using `sh dbg.sh` in your Terminal.

# What does this do?
#   - Builds an executable, then runs the executable passing the specified
#      XML file as an argument via `-file:THE_FILE.xml`.

# Optimize for speed
#   - This purposefully does not use the most aggressive optimization setting.
#   - If the build feels too slow, remove -o.
odin build . -o:speed

./odin-translation-sort -file:YOUR_FILE.xml
