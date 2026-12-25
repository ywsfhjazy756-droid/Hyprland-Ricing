-- Short, snappy animations that stay smooth on integrated graphics.
local S = require("modules.lib").settings()

hl.config({ animations = { enabled = S.animations } })

hl.curve("smooth", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "windows", enabled = true, speed = 3.5, bezier = "smooth", style = "popin 88%" })
-- New windows rise from the bottom of the screen
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "smooth", style = "slide bottom" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5, bezier = "quick", style = "popin 88%" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "smooth" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 2.5, bezier = "smooth", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "smooth", style = "slidefade 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "smooth", style = "slidefadevert 20%" })
