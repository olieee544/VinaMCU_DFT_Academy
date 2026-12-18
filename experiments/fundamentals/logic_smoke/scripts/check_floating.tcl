read_db build/logic_smoke/physical/final/odb/logic_smoke.odb

set block [ord::get_db_block]
set count 0

puts "========== FINAL SIGNAL CONNECTIVITY =========="

foreach net [$block getNets] {

    set type [$net getSigType]

    if {$type eq "POWER" || $type eq "GROUND"} {
        continue
    }

    set drivers 0
    set loads 0

    foreach iterm [$net getITerms] {
        set direction [[$iterm getMTerm] getIoType]

        if {$direction eq "OUTPUT" || $direction eq "INOUT"} {
            incr drivers
        }

        if {$direction eq "INPUT" || $direction eq "INOUT"} {
            incr loads
        }
    }

    foreach bterm [$net getBTerms] {
        set direction [$bterm getIoType]

        if {$direction eq "INPUT" || $direction eq "INOUT"} {
            incr drivers
        }

        if {$direction eq "OUTPUT" || $direction eq "INOUT"} {
            incr loads
        }
    }

    puts "NET [$net getName]: drivers=$drivers loads=$loads"

    if {$drivers == 0 || $loads == 0} {
        puts "  [format {REVIEW: incomplete connectivity}]"
        incr count
    }
}

puts "FINAL_NETS_REQUIRING_REVIEW=$count"

exit
