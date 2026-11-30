#!/bin/bash

# Bit too chaotic with the different dates and outcomes so I am just copying each model "manually"
# NOTE: copying only the files that are needed

MOVE_FROM="/home/sdefina/I2A/results"
cd $MOVE_FROM

MOVE_TO="/home/sdefina/I2A/RP-brain/results"

HEMIS="lh rh"
OUTCS="area thickness w_g.pct"

for o in $OUTCS; do
  for h in $HEMIS; do

    cp $MOVE_FROM/stack_names.txt $MOVE_TO
    # cp $MOVE_FROM/${h}.${o}.issues.log $MOVE_TO/${h}.${o}.issues-model.log
    cp $MOVE_FROM/${h}.${o}.stack*.coef.mgh $MOVE_TO
    cp $MOVE_FROM/${h}.${o}.stack*.ocn.mgh $MOVE_TO
  done
done
