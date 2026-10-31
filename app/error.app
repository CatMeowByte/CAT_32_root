# Error
# Shows dismissable error popup
# version: 0.0.0a

### Variable ###

use video

con DISPLAY_WIDTH = 120
con DISPLAY_HEIGHT = 160
con POPUP_BORDER = 4 # 1 character for left and right side, 4 pixel on top and bottom side
con POPUP_GAP = 4 # space between header and content and button
con BUTTON_WIDTH = 32
con BUTTON_HEIGHT = 8

str errors[24]
errors[0] = "out of memory"
errors[1] = "invalid file handle"
errors[2] = "division by zero"
errors[3] = "stack overflow"
errors[4] = "stripe capacity exceeded"
errors[5] = "failed to open file"
errors[6] = "bad instruction"
errors[7] = "timer overflow"
errors[8] = "a stripe read past its capacity and returned garbage data"
errors[9] = "the filesystem ran out of space while writing the last chunk"
errors[10] = "the audio channel stayed busy and the duty cycle fell below the allowed floor"
errors[11] = "a nested stripe reference points to data that was already freed"
errors[12] = "the video buffer drew text beyond the right edge of the screen"
errors[13] = "the process slot stayed occupied while the app failed to launch"
errors[14] = "a memory address read fell outside the mapped region"
errors[15] = "the program counter and the stack pointer disagree on the next value"
errors[16] = "an instruction reached a state where the stack pointer and the program counter disagree on where the next value lives"
errors[17] = "the audio module received a tone on a channel that is already busy and the duty cycle fell below the allowed floor"
errors[18] = "a nested stripe reference points to freed data because the parent stripe got reassigned while a child still held the address"
errors[19] = "the process manager attempted to launch an app file that is empty, and the resulting slot stayed occupied in a broken state"
errors[20] = "the filesystem tried to create a directory that already exists and the returned code clashed with a pending write operation"
errors[21] = "the video blit requested a source region larger than the sprite sheet and the destination overflowed the right edge of the screen"
errors[22] = "the interpreter popped an empty stack while unwinding a call and the return address pointed into a freed stripe region"
errors[23] = "the display drew text where the background color matched the foreground and the result became invisible inside the popup box"

str buffer[128] # length is a flag

var rng = 0
var log_pointer = memory.peek(11292$) # points to line start # increase each dismiss

### Utilities ###

# circular buffer read line
func log_read(destination, pointer)
 var base = 11296$
 var address = str.address(destination)
 var count = 0$
 var cursor = pointer >> 16
 while ((memory.peek(base + cursor) && 255$) != 10$)
  memory.copy(base + cursor, address + count, 1$)
  cursor = (cursor + 1$) && 1023$
  count = count + 1$
 str.len(destination, count << 16)

### Step ###

func log_check()
 var head = memory.peek(11284$)
 var distance = (head - log_pointer) % 1024
 if !str.len(buffer) & distance & distance < 1023
  log_read(buffer, log_pointer)

func step()
 rng = rng * 25173 + 13849

 log_check()

 # simulate emit error
 if button(5) == 1
  var random_index = rng % str.cap(errors)
  log.output(errors[random_index])

 # dismiss
 # TODO: prevent passthroguh
 if button(4) == -1 & str.len(buffer)
  log_pointer = (log_pointer + str.len(buffer) + 1) && 1023
  str.len(buffer, 0)

### Draw ###

# draw seems not cleanly earsing because its still hasnt implemented as service yet so it run on process 0 below the input bar

# draw text with word wrap
func text_wrap(x, y, string, fg, bg:0, wrap:0)
 if wrap <= 0
  text(x, y, string, fg, bg)
  return

 str line[8]
 var line_start = 0
 var word_start = 0

 var pos = 0
 while pos <= str.len(string)
  if pos == str.len(string) | str.char(string, pos) == 32$
   if pos - line_start > wrap
    str.sub(line, string, line_start, word_start - line_start)
    text(x, y, line, fg, bg)
    y = y + 8
    line_start = word_start
   word_start = pos + 1
  pos = pos + 1

 str.sub(line, string, line_start, str.len(string) - line_start)
 text(x, y, line, fg, bg)

func draw_popup()
 con CENTER_X = DISPLAY_WIDTH / 2

 var wrap_width = (DISPLAY_WIDTH / 4) - 2
 var line_total = ((str.len(buffer) + wrap_width - 1) / wrap_width) && -1
 var popup_height = (POPUP_BORDER * 2) + 8 + (POPUP_GAP * 2) + BUTTON_HEIGHT + (line_total * 8)
 var popup_y = (DISPLAY_HEIGHT - popup_height) / 2
 var button_y = popup_y + popup_height - POPUP_BORDER - BUTTON_HEIGHT

 # enable black
 alpha(0, 1)

 # popup
 rect(0, popup_y, DISPLAY_WIDTH, popup_height, 2)
 text(CENTER_X - 10, popup_y + POPUP_BORDER, "ERROR", 0, 2)

 # text
 text_wrap(POPUP_BORDER, popup_y + POPUP_BORDER + 8 + POPUP_GAP, buffer, 0, 2, wrap_width)
 # text goes here and take this much space
 # rect(POPUP_BORDER, popup_y + POPUP_BORDER + 8 + POPUP_GAP, wrap_width * 4, line_total * 8, 0, 0)

 # use other color for alpha
 alpha(10, 0)

 # button
 # prefer alternative method for dismiss
 var is_pressed = button(4) > 0
 rect(CENTER_X - (BUTTON_WIDTH / 2), button_y, BUTTON_WIDTH, BUTTON_HEIGHT, 0, is_pressed)
 text(CENTER_X - 4, button_y, "OK", 2 * is_pressed, 10)

# FIXME: text() draw the escape too
var spin = 0
func draw_spinner()
 spin = (spin + 1) % 30
 var count = 0
  while count <= spin
   text(0 + (count * 4), 0, ">", 7)
   count = count + 1

func draw()
 clear(5)
 draw_spinner()

 # show popup
 if str.len(buffer)
  draw_popup()
