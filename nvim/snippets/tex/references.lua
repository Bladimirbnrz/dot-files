---@diagnostic disable: undefined-global
local function ref(name, desc)
  return s({ trig = "\\" .. name, desc = desc }, fmta("\\" .. name .. "{<>}", { i(1) }))
end

return {
  ref("ref", "Reference"),
  ref("eqref", "Equation reference"),
  ref("url", "URL"),
  ref("cite", "Citation"),
  ref("pageref", "Page reference"),
  ref("label", "Label"),
  ref("fullcite", "Full citation"),
  ref("autocite", "Auto citation"),
  ref("parencite", "Parenthetical citation"),
}
