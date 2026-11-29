# synth.tcl
#
# YOSYS Synthesys for EZero Board 
#
# Environment variables
#   PCBNAME   board name: selects library files, top module, defines  (required)
#             known boards: EZerov1
#   OUT       output directory                                        (required)
#   USER_V    user Verilog files, space separated                     (optional)
#   USER_SV   user SystemVerilog files, space separated               (optional)
#   DEFS      extra defines for Verilog, e.g. "-DCOUNT_W=8"           (optional)
#   STAGES    synth_lattice -run ranges, space separated
#             (default: "begin:map_gates map_gates:map_cells map_cells:")
#
#
#  script run example:
#   PCBNAME=EZerov1 OUT=build/demo \
#   USER_V="src/counter.v" USER_SV="src/top_sv.sv" \
#   yosys -l build/demo/yosys.log -c steps.tcl
variable SCRIPTLOCATION [file normalize [info script]]

proc env_or {name default} {
    if {[info exists ::env($name)]} {
        return $::env($name)
    }
    return $default
}

proc env_list {name} {
    return [string trim [env_or $name ""]]
}

proc fail {msg} {
    puts stderr "synth.tcl: ERROR: $msg"
    exit 1
}
proc pinfo {msg} {
    puts stdout "synth.tcl: INFO: $msg"
}
proc pdebug {msg} {
    puts stdout "synth.tcl: DEBUG: $msg"
}

proc split_by_ext {files} {
    set v {}
    set sv {}
    foreach f $files {
        if {[string tolower [file extension $f]] eq ".sv"} {
            lappend sv $f
        } else {
            lappend v $f
        }
    }
    return [list $v $sv]
}

# select config for PCB
set KNOWN_PCBS {EZerov1}

if {![info exists ::env(PCBNAME)] || [string trim $::env(PCBNAME)] eq ""} {
    fail "PCBNAME is not set. Known boards: $KNOWN_PCBS"
}
set PCB [string trim $::env(PCBNAME)]

set LIB_V      {}
set LIB_SV     {}
set PCB_DEFS   {}
set TOP_FILE   {}
set TOP_MODULE {}

switch -exact -- $PCB {
    EZerov1 {
        set LIB_V    { ./top_EZerov1.v ./xo2_prim.v}
        set LIB_SV   {}
        set PCB_DEFS {-DPCB_EZEROV1=1 -DPCB_EZERO=1}
        set TOP_FILE {top_EZerov1.v}
        set TOP_MODULE {top_EZerov1}
    }
    
    default {
        fail "unknown PCBNAME '$PCB'. Known boards: $KNOWN_PCBS"
    }
}

set USER_V  [env_list USER_V]
set USER_SV [env_list USER_SV]


if {![info exists ::env(OUT)]} {
    fail "OUT is not set"
}
set OUT    $::env(OUT)
set DEFS   [concat $PCB_DEFS [env_list DEFS]]
set STAGES [env_or STAGES "begin:map_gates map_gates:map_cells map_cells:"]

set FILES [concat $LIB_V $LIB_SV $USER_V $USER_SV]

if {[llength $USER_V] + [llength $USER_SV] == 0} {
    fail "no user files: set USER_V and/or USER_SV"
}
foreach F $FILES {
    if {![file exists $F]} {
        fail "file not found: $F (run from the project folder)"
    }
}

file mkdir $OUT
set FD [open $OUT/files.txt w]
puts $FD "PCBNAME $PCB"
puts $FD "TOP_FILE $TOP_FILE"
puts $FD "DEFS $DEFS"
foreach F $FILES {
    puts $FD $F
}
close $FD

pinfo "board $PCB, top $TOP_FILE, [llength $FILES] files (list in $OUT/files.txt)"

# Read the sources
set HAS_SV [expr {[llength $LIB_SV] > 0 || [llength $USER_SV] > 0}]

if {$HAS_SV} {
    pinfo "SV present, reading all files with read_slang"
    yosys read_slang {*}$DEFS {*}$FILES --top $TOP_MODULE
} else {
    pinfo "V only, reading with read_verilog"
    foreach F $FILES {
        yosys read_verilog {*}$DEFS $F
    }
    yosys hierarchy -top $TOP_MODULE
}

# RTL
yosys proc
yosys opt_clean
#yosys synth_lattice -family xo2 -json $OUT/netlist.json

# show stages output too
set N [llength $STAGES]
set I 1
foreach ST $STAGES {
    set LABEL [lindex [split $ST :] 1]
    if {$LABEL eq ""} {
        set LABEL end
    }
    set CMD [list synth_lattice -family xo2 -top $TOP_MODULE -run $ST]
    if {$I == $N} {
        lappend CMD -json $OUT/netlist.json
    }
    yosys {*}$CMD

    set TAG [format %02d_%s $I $LABEL]
    yosys tee -o $OUT/stat_$TAG.txt stat
    yosys show -format svg -prefix $OUT/$TAG -viewer none -stretch $TOP_MODULE
    incr I
}