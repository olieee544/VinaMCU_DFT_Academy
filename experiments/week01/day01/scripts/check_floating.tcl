read_db $::env(DAY01_ODB)
set bad 0
foreach net [[ord::get_db_block] getNets] {
 if {[$net getSigType] in {POWER GROUND}} {continue}
 set d 0; set l 0
 foreach t [$net getITerms] {set io [[$t getMTerm] getIoType]; if {$io in {OUTPUT INOUT}} {incr d}; if {$io in {INPUT INOUT}} {incr l}}
 foreach t [$net getBTerms] {set io [$t getIoType]; if {$io in {INPUT INOUT}} {incr d}; if {$io in {OUTPUT INOUT}} {incr l}}
 puts "[$net getName] drivers=$d loads=$l"
 if {$d != 1 || $l == 0} {incr bad}
}
puts "FINAL_NETS_REQUIRING_REVIEW=$bad"
if {$bad != 0} {exit 1}
exit
