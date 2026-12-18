read_db $::env(DAY02_ODB)
set bad 0
foreach net [[ord::get_db_block] getNets] {
 if {[$net getSigType] in {POWER GROUND}} {continue}
 set d 0; set l 0
 foreach it [$net getITerms] {set dir [[$it getMTerm] getIoType]; if {$dir eq "OUTPUT"} {incr d}; if {$dir eq "INPUT"} {incr l}}
 foreach bt [$net getBTerms] {set dir [$bt getIoType]; if {$dir eq "INPUT"} {incr d}; if {$dir eq "OUTPUT"} {incr l}}
 puts "[$net getName] drivers=$d loads=$l"
 if {$d != 1 || $l < 1} {incr bad}
}
puts "FINAL_NETS_REQUIRING_REVIEW=$bad"
if {$bad > 0} {exit 1}
