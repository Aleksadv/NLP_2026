local path = assert(arg[1], "usage: lua ballots.lua input")
local seen, totals, issues = {}, {A=0,B=0}, {}
local line, accepted, duplicates = 0,0,0
for s in io.lines(path) do
  line = line+1
  local id, choice = s:match("^%s*(%d+)%s+([AB])%s*$")
  if not id then
    table.insert(issues, "invalid line "..line)
  elseif seen[id] then
    duplicates = duplicates+1
    table.insert(issues, "duplicate line "..line.." first "..seen[id])
  else
    seen[id] = line
    totals[choice] = totals[choice]+1
    accepted = accepted+1
  end
end
local f = assert(io.open("report.txt","w"))
f:write("A=",totals.A," B=",totals.B,"\n")
for _,msg in ipairs(issues) do f:write(msg,"\n") end
assert(f:close())
print(("accepted=%d duplicates=%d"):format(accepted,duplicates))
