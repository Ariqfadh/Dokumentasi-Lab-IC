#!/bin/bash

RTL_DIR="."

DESIGN_FILES=(
    "$RTL_DIR/counter.v"
    "$RTL_DIR/tb_counter.v"
)

xrun "${DESIGN_FILES[@]}" \
    -64bit \
    -sv \
    -top counter_tb \
    -timescale 1ns/1ps \
    -access +rwc \
    -l xrun.log

