# Input Bar

use video
var is_home_held = 0
var checker_flip = 0

func draw_button(id, x, y)
 var state = button(id)
 var color = 14
 if state == -1
  color = 15
 elif state == 1
  color = 12
 elif state > 1
  color = 13
 pixel(x, y, color)

func step()
 var b4 = button(4)
 var b5 = button(5)
 var b6 = button(6)
 var b7 = button(7)

 if b4 > 1 & b5 > 1 & b6 > 1 & b7 > 1
  is_home_held = 1

 if is_home_held & b4 <= 0 & b5 <= 0 & b6 <= 0 & b7 <= 0
  is_home_held = 0
  run("/app/file_manager.app")

func draw()
 alpha(0, 1)
 # rect(0, 0, 120, 20, 0, 1)
 # rect(0, 140, 120, 20, 0, 1)
 alpha(0, 0)

 draw_button(0, 3, 154)
 draw_button(1, 3, 158)
 draw_button(2, 1, 156)
 draw_button(3, 5, 156)
 draw_button(5, 3, 156)

 draw_button(4, 118,158)

 draw_button(6, 1, 1)
 draw_button(7, 118, 1)

 # hold
 if is_home_held
  # checkerboard pattern
  alpha(0, 1)
  var y = 0
  while y < 160
   var x = 0
   while x < 120
    if (x + y + checker_flip) % 2 == 0
     pixel(x, y, 0)
    x = x + 1
   y = y + 1

  # alternate pattern
  checker_flip = !checker_flip

  # info
  text(16, 76, "Return to File Manager", 12, 0)