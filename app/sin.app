# Sin Test

use video

con center_x = 60
con center_y = 80
con radius = 35

# 1/128 turn per tick
con step_base = 0.0078125 / 2
con speed_base = 2

var angle = -1
var pointer_y = 80
var pointer_x = 60

func step()
 var multiplier = 1

 # context = half, trigger = double
 if button(6) > 0
  multiplier = 0.5
 if button(7) > 0
  multiplier = 2

 angle = angle + ((button(5) > 0) - (button(4) > 0)) * step_base * multiplier

 pointer_x = pointer_x + ((button(3) > 0) - (button(2) > 0)) * speed_base * multiplier
 pointer_y = pointer_y + ((button(1) > 0) - (button(0) > 0)) * speed_base * multiplier

func draw()
 clear(0)

 var sin_val = sin(angle)
 var cos_val = cos(angle)
 var atan2_val = atan2(pointer_x - center_x, pointer_y - center_y)
 var hypot_val = hypot(pointer_x - center_x, pointer_y - center_y)

 circle(center_x, center_y, radius, 14, 0)
 circle(center_x + cos_val * radius, center_y + sin_val * radius, 2, 12, 1)

 str num_buf[8]

 # degrees centered
 string.from_n(num_buf, angle * 360)
 text(60 - num_buf[0] * 2, 76, num_buf, 14, 0)

 # sin
 string.from_n(num_buf, sin_val)
 text(4, 123, "sin", 2, 0)
 text(20, 123, num_buf, 3, 0)

 # cos
 string.from_n(num_buf, cos_val)
 text(4, 131, "cos", 9, 0)
 text(20, 131, num_buf, 10, 0)

 # line
 var pad = 16
 line(pad, center_y, pad, center_y + sin_val * radius, 2)
 line(center_x, 20 + pad, center_x + cos_val * radius, 20 + pad, 9)

 # pointer
 rect(pointer_x - 1, pointer_y - 1, 3, 3, 12, 0)

 # atan2
 string.from_n(num_buf, atan2_val)
 text(4, 21, "atan2", 3, 0)
 text(28, 21, num_buf, 4, 0)

 # hypot
 string.from_n(num_buf, hypot_val)
 text(4, 30, "hypot", 7, 0)
 text(28, 30, num_buf, 6, 0)