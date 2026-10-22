-- Run with texlua from any directory; exercise the actual package helpers.
local directory = arg[0]:match("^(.*)/") or "."
local handle = assert(io.open(directory .. "/../mlody-command.sty", "r"))
local style = handle:read("*a")
handle:close()
local opening, closing = "\\begin{luacode*}", "\\end{luacode*}"
local _, first = assert(style:find(opening, 1, true))
local last = assert(style:find(closing, first + 1, true))
local source = style:sub(first + 1, last - 1)

assert(load(source .. [==[
local marker = mlody_command_boundary_marker
local fragment = "\\begin{mlodyreploutput}\n\\mlodyreplline{result}\n\\end{mlodyreploutput}"
local noise = "Build profile: test\nBuilding library...\n"
local function cleaned(text)
  return mlody_command_strip_haskell_build_output(mlody_command_strip_ansi(text))
end
local function parts(text, count)
  return mlody_command_split_output(cleaned(text), count)
end
local function empty(text) return text:match("^%s*$") ~= nil end

assert(cleaned(noise .. fragment) == fragment)
assert(cleaned("Compiler failed before running the REPL") == "Compiler failed before running the REPL")
local leading = parts(noise .. marker .. "\n" .. fragment, 2)
assert(empty(leading[1]) and leading[2]:find("result", 1, true))
local trailing = parts(fragment .. "\n" .. marker .. "\n", 2)
assert(trailing[1]:find("result", 1, true) and empty(trailing[2]))
local silent = parts(noise .. marker .. "\n" .. marker .. "\n", 3)
assert(empty(silent[1]) and empty(silent[2]) and empty(silent[3]))
assert(empty(parts("", 1)[1]))
local middle = parts(fragment .. "\n" .. marker .. "\n" .. marker .. "\n" .. fragment, 3)
assert(empty(middle[2]))
assert(not pcall(function() parts(fragment, 2) end))

local printed = {}
texio = {write_nl = function() end}
tex = {sprint = function(value) printed[#printed + 1] = value end}
local failure_path = "/tmp/mlody-command-inline-failure-test.txt"
mlody_command_render_failure_inline(
  "Expected output unavailable.",
  "\\begin{mlodyreploutput}\n\\mlodyreplline{intentional failure}\n\\end{mlodyreploutput}",
  failure_path,
  17,
  "intentional-test-command"
)
local failure = assert(io.open(failure_path .. ".error.txt", "r"))
local failure_text = failure:read("*a")
failure:close()
os.remove(failure_path .. ".error.txt")
assert(failure_text:find("Expected output unavailable.", 1, true))
assert(failure_text:find("intentional failure", 1, true))
assert(table.concat(printed, "\n"):find("\\mlodycommandmarkfailed", 1, true))
assert(table.concat(printed, "\n"):find("mlodycommanderrorcode{17}", 1, true))
print("12 command-transcript checks passed")
]==], "command-transcripts"))()
