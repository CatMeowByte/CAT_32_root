# Elif Test

var color = 0
str text[1]

func step()
 color = 2 # red is initial or a total failure probably

 if button(0) # up
  color = 3 # orange
 elif button(1) # down
  color = 6 # green
 elif button(2) # left
  color = 9 # blue
 elif button(3) # right
  color = 1 # purple
 else # unpressed
  color = 0 # black

func draw()
 video.clear(color)
 video.text(60 - 2, 80 - 4, str.from_n(text, color), 12)