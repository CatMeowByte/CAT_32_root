# blit test

use video

con SRC_X = 8
con SRC_Y = 0
con SRC_W = 8
con SRC_H = 8
con SCREEN_W = 120
con SCREEN_H = 160
con SCALE_DEFAULT = 8
con DEBOUNCE_ONCE = 4
con DEBOUNCE_NEXT = 1

var scale_horizontal = SCALE_DEFAULT
var scale_vertical = SCALE_DEFAULT
var rotation = 0
var is_hflip = 0
var flag = 0

func init()
 scale_horizontal = SCALE_DEFAULT
 scale_vertical = SCALE_DEFAULT
 rotation = 0
 is_hflip = 0

func step()
 var key_up = button(0)
 var key_down = button(1)
 var key_left = button(2)
 var key_right = button(3)

 scale_vertical = scale_vertical - (key_up == 1 || (key_up >= DEBOUNCE_ONCE && (key_up - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0))
 scale_vertical = scale_vertical + (key_down == 1 || (key_down >= DEBOUNCE_ONCE && (key_down - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0))
 scale_horizontal = scale_horizontal - (key_left == 1 || (key_left >= DEBOUNCE_ONCE && (key_left - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0))
 scale_horizontal = scale_horizontal + (key_right == 1 || (key_right >= DEBOUNCE_ONCE && (key_right - DEBOUNCE_ONCE) % DEBOUNCE_NEXT == 0))

 if button(6) == 1
  is_hflip = 1 - is_hflip
 if button(7) == 1
  rotation = (rotation + 1) % 4
 if button(5) == 1
  init()

func draw()
 flag = (is_hflip * 4) || rotation
 clear(0)

 video.blit(SRC_X, SRC_Y, SRC_W, SRC_H, SCREEN_W / 2, SCREEN_H / 2, scale_horizontal, scale_vertical, flag)

 str num_buffer[4]
 text(2, 2,  "w:", 15, 0)
 text(10, 2,  string.from_n(num_buffer, scale_horizontal), 15, 0)
 text(2, 10, "h:", 15, 0)
 text(10, 10, string.from_n(num_buffer, scale_vertical), 15, 0)
 text(2, 18, "f:", 15, 0)
 text(10, 18, string.from_n(num_buffer, flag), 15, 0)
 text(2, 26, "r:", 15, 0)
 text(10, 26, string.from_n(num_buffer, rotation), 15, 0)
 text(2, 34, "m:", 15, 0)
 text(10, 34, string.from_n(num_buffer, is_hflip), 15, 0)