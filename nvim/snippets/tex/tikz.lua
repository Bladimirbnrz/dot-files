---@diagnostic disable: undefined-global
-- TikZ snippets: only shown and expanded inside a tikzpicture environment.
local tex = require("utils.snippets.tex")

local function tz(triggers, desc, nodes)
  if type(triggers) == "string" then
    triggers = { triggers }
  end
  triggers.common = vim.tbl_extend("force", tex.tikz, { desc = desc })
  return ms(triggers, nodes)
end

return {
  tz({ "\\coordinate", "coordinate" }, "Add a coordinate in tikz",
    fmta("\\coordinate (<>) at (<>);<>", { i(1), i(2), i(0) })),
  tz("line", "Draw a line in tikz",
    fmta("\\draw[<>] (<>) -- (<>); <>", { i(1), i(2), i(3), i(0) })),
  tz("triangle", "Draw a triangle in tikz",
    fmta("\\draw[<>] (<>) -- (<>) -- (<>) --cycle;<>", { i(1), i(2), i(3), i(4), i(0) })),
  tz("quadri", "Draw a quadrilateral in tikz",
    fmta("\\draw[<>] (<>) -- (<>) -- (<>) -- (<>) --cycle;<>", { i(1), i(2), i(3), i(4), i(5), i(0) })),
  tz("angle", "Draw a simple angle",
    fmta("\\pic[draw, angle radius=<>] {angle = <>--<>--<>};<>", { i(1), i(2), i(3), i(4), i(0) })),
  tz("anglabel", "Draw an angle with label",
    fmta('\\pic[draw, angle radius=<>, "$<>$", angle eccentricity=1.3] {angle = <>--<>--<>};<>',
      { i(1), i(2, "name"), i(3), i(4), i(5), i(0) })),
  tz("rangle", "Draw a right angle",
    fmta("\\pic[draw, angle radius=<>]{right angle = <>--<>--<>};<>", { i(1), i(2), i(3), i(4), i(0) })),
}
