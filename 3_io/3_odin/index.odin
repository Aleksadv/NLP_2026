package main
import "core:os"
import "core:fmt"
import "core:strings"
import "core:strconv"
main :: proc() {
    if len(os.args) != 3 { fmt.eprintln("usage: index data index"); os.exit(2) }
    data, e := os.read_entire_file(os.args[1], context.temp_allocator)
    idx, f := os.read_entire_file(os.args[2], context.temp_allocator)
    if e != nil || f != nil { fmt.eprintln("input error"); os.exit(1) }
    report: strings.Builder
    defer strings.builder_destroy(&report)
    for raw, i in strings.split(string(idx), "\n") {
        fields := strings.fields(raw)
        if len(fields) == 0 { continue }
        reason := "expected offset and length"
        if len(fields) == 2 {
            off, a := strconv.parse_int(fields[0], 10)
            size, b := strconv.parse_int(fields[1], 10)
            if !a || !b { reason = "invalid integer" }
            else if off < 0 || size <= 0 { reason = "negative offset or nonpositive length" }
            else if off > len(data) || size > len(data)-off { reason = "outside file" }
            else { reason = "OK" }
        }
        fmt.sbprintf(&report, "line %d: %s\n", i+1, reason)
    }
    result := strings.to_string(report)
    if os.write_entire_file("report.txt",result) != nil { os.exit(1) }
    fmt.print(result)
}
