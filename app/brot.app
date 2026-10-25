# Mandelbrot

use video

con WIDTH = 120
con HEIGHT = 160
con MAX_ITER = 32
con BAILOUT = 4
con DEBOUNCE_ONCE = 16
con DEBOUNCE_NEXT = 8

var center_x = 0
var center_y = 0
var scale = 40
var dirty = 1

func render()
 clear(0)
 var y = 0
 while y < HEIGHT
  var x = 0
  while x < WIDTH
   var cx = (x - 60) / scale + center_x
   var cy = (y - 80) / scale + center_y
   var zx = 0
   var zy = 0
   var i = 0
   while i < MAX_ITER
    if zx*zx + zy*zy > BAILOUT
     break
    var temp = zx*zx - zy*zy + cx
    zy = 2*zx*zy + cy
    zx = temp
    i = i + 1
   pixel(x, y, i)
   x = x + 1
  y = y + 1
 dirty = 0

func step()
 var key_up = button(0)
 var key_down = button(1)
 var key_left = button(2)
 var key_right = button(3)
 var key_ok = button(4)
 var key_zoom_out = button(6)
 var key_zoom_in = button(7)

 var speed_pan = 10 / scale

 if key_up == 1 || (key_up >= DEBOUNCE_ONCE && (key_up - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0)
  center_y = center_y - speed_pan
  dirty = 1

 if key_down == 1 || (key_down >= DEBOUNCE_ONCE && (key_down - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0)
  center_y = center_y + speed_pan
  dirty = 1

 if key_left == 1 || (key_left >= DEBOUNCE_ONCE && (key_left - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0)
  center_x = center_x - speed_pan
  dirty = 1

 if key_right == 1 || (key_right >= DEBOUNCE_ONCE && (key_right - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0)
  center_x = center_x + speed_pan
  dirty = 1

 if key_zoom_in == 1
  if scale < 20480
   scale = scale * 2
   dirty = 1

 if key_zoom_out == 1
  scale = scale / 2
  dirty = 1

 if key_ok == 1
  center_x = 0
  center_y = 0
  scale = 40
  dirty = 1

func draw()
 if dirty
  render()