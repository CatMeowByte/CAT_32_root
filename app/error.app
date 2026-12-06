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

con LOG_OUTPUT_BASE = 11296$
con LOG_ERROR_BASE = 12332$

str text_output[12]
text_output[0] = "boot finished"
text_output[1] = "video module ready"
text_output[2] = "process slot 1 running"
text_output[3] = "log window cleared"
text_output[4] = "video module cleared the framebuffer and set every palette entry back to its base color index"
text_output[5] = "process manager copied the app file into logic memory and pointed the counter at the first instruction"
text_output[6] = "audio module opened a tone on channel 2 and marked the duty value at the top of its range"
text_output[7] = "log reader copied the newest line into the popup stripe and stopped at the line marker byte"
text_output[8] = "filesystem mounted the root stripe, walked the directory table chunk by chunk, and reported the total byte count of every app file found inside the launch folder"
text_output[9] = "interpreter ran the step handler of the active app, popped two arguments from the stack, pushed the return value back, and reset the counter to the next instruction byte"
text_output[10] = "video module measured the popup from the wrapped line count, placed the box in the middle column of the screen, drew the border, and printed the title glyph by glyph"
text_output[11] = "process manager scanned the launch queue, took the app path from the head entry, copied the bytecode into slot two logic memory, and moved the slot state from waiting to running"

str text_info[12]
text_info[0] = "cache warmed"
text_info[1] = "clock synced"
text_info[2] = "counter set"
text_info[3] = "frame drawn"
text_info[4] = "stacker floor moved past one call frame and the framer pointer followed the new floor"
text_info[5] = "timer wheel released a waiting task and pushed the task slot back onto the ready stripe"
text_info[6] = "video module resized the blit region so the sprite sheet width matched the destination width"
text_info[7] = "filesystem wrote the last chunk of the stripe in one pass and updated the directory table length"
text_info[8] = "interpreter finished the call frame of the step handler, lifted the return address from the frame list, restored the counter to that address, and marked the frame floor one slot lower"
text_info[9] = "audio module received a new key on channel 3, snapped the duty value to the requested range, marked the channel busy, and left the previous frequency in the slide table"
text_info[10] = "process manager read the app header, checked the bytecode size against the logic region capacity, copied the body into slot memory, and set the writer pointer past the last instruction"
text_info[11] = "video module counted the wrapped lines from the buffer length, set the popup height from that count, centered the box on the screen, and drew the button row below the text block"

str text_notify[12]
text_notify[0] = "queue filled"
text_notify[1] = "cache near full"
text_notify[2] = "tone fading"
text_notify[3] = "frame late"
text_notify[4] = "launch queue filled past half of its capacity during the last step"
text_notify[5] = "log window reached half of the stripe and the tail pointer moved"
text_notify[6] = "audio channel held its key past the slide end across two frames"
text_notify[7] = "popup box sat within one glyph of the screen bottom edge"
text_notify[8] = "process manager read the launch queue faster than the step loop cleared entries, so the queue held six app paths at the end of the frame"
text_notify[9] = "filesystem chunk table filled past three quarters of the stripe, and the next directory entry would sit at the last chunk slot of the table"
text_notify[10] = "interpreter ran the step handler with two frames still open from the previous tick, and the frame list sat within one slot of the stacker floor"
text_notify[11] = "audio module queued the third tone on the same channel while the first tone slid across the key range, and the duty table stayed at the top of its range"

str text_warn[12]
text_warn[0] = "low disk space"
text_warn[1] = "slow frame"
text_warn[2] = "busy channel"
text_warn[3] = "thin margin"
text_warn[4] = "duty cycle fell below the allowed floor while the channel stayed busy across two full frames"
text_warn[5] = "video buffer drew text beyond the right edge and the last glyph landed outside the popup box"
text_warn[6] = "stripe read went past its marked capacity and returned the bytes of the next chunk inside the same region"
text_warn[7] = "process slot stayed occupied while the launch of the app file stopped midway through the copy"
text_warn[8] = "log window filled to the top of the stripe, dropped the oldest line from the tail end, and kept the newest text inside the window while the reader pointer still pointed at the freed line"
text_warn[9] = "audio module queued two tones on one channel, so the second tone waited on the duty table until the first tone finished its slide across the key range"
text_warn[10] = "filesystem wrote the last chunk with a thin margin of free space left, and the next write of the same size would land on the chunk fence of the directory table"
text_warn[11] = "interpreter ran a nested stripe reference where the child pointer sat close to the stripe capacity, and the next field read landed on the header word of the parent stripe"

str text_error[12]
text_error[0] = "handle outside the stripe"
text_error[1] = "stack overflow"
text_error[2] = "chunk pointer past capacity"
text_error[3] = "blit read past sprite end"
text_error[4] = "memory address read fell outside the mapped region and returned bytes from the process slot above"
text_error[5] = "call frame floor sat above the stack pointer while the framer pointer still pointed at the older frame"
text_error[6] = "app file header size read above the file size, so the bytecode copy ran past the end of the app stripe"
text_error[7] = "file open returned a handle that pointed outside the stripe capacity of the destination buffer"
text_error[8] = "interpreter lifted the return address from the call frame, found the frame floor sitting above the stacker position, and stopped the step loop before the next bytecode read touched the freed frame list"
text_error[9] = "filesystem looked up a directory entry, found the chunk pointer above the stripe capacity, returned a read failure to the caller, and left the destination buffer holding the bytes of the previous line"
text_error[10] = "audio module received a tone on a channel already marked busy, the duty value fell below the allowed floor, and the frequency table kept the key from the previous tone across the whole frame"
text_error[11] = "process manager launched an app file with an empty body, set the writer pointer at the header byte, and left the slot marked occupied with the counter pointing at the first byte past the file end"

str text_fatal[12]
text_fatal[0] = "counter lost"
text_fatal[1] = "stripe freed twice"
text_fatal[2] = "slot locked"
text_fatal[3] = "kernel halt"
text_fatal[4] = "program counter and stack pointer disagree on the next value while the step loop keeps running the same frame"
text_fatal[5] = "nested stripe reference points to freed data because the parent stripe got reassigned across two copy passes"
text_fatal[6] = "framebuffer pointer moved past the video region end and the following draw wrote into the palette table"
text_fatal[7] = "two process slots hold the same app pointer and both run one bytecode on the same stack at once"
text_fatal[8] = "memory map lost the log region while the error region stayed inside the window, so every line read walks into the next region and the line marker byte shows up at the head slot of the wrong buffer"
text_fatal[9] = "interpreter looped on a return instruction that points at itself, filled every call frame slot in the frame list, and stopped at the stacker floor with the framer pointer above the counter"
text_fatal[10] = "log region and error region share one head slot, so each write moves the window of the other buffer, and the reader pointer for both walk the same bytes under different tags"
text_fatal[11] = "process manager found the launch queue entry pointing at a stripe that got freed while the app still held the address, copied stray bytes into slot logic memory, and set the counter past the last instruction of the body"

str text_group_error[5] = text_info, text_notify, text_warn, text_error, text_fatal

str buffer[128] # length is a flag

var rng = 0
var log_output_pointer = memory.peek(11292$) # points to line start # increase each dismiss
var log_error_pointer = memory.peek(12328$)

var log_source = 0
var log_color_primary = 13
var log_color_secondary = 0

str log_header[4]

str raw[128]

var log_process = 0$
var log_severity = 0$
var log_length = 0$

### Utilities ###

# circular buffer read line
func log_read(destination, pointer, base)
 var address = str.address(destination)
 var count = 0$
 var cursor = pointer >> 16
 while ((memory.peek(base + cursor) && 255$) != 10$)
  memory.copy(base + cursor, address + count, 1$)
  cursor = (cursor + 1$) && 1023$
  count = count + 1$
 str.len(destination, count << 16)

func log_crop(source, display)
 var mark_end = 0
 var source_length = str.len(source)

 while mark_end < source_length & str.char(source, mark_end) != 32$
  mark_end = mark_end + 1

 log_process = str.char(source, 0) - 48$
 log_severity = 0$
 if mark_end > 1
  log_severity = str.char(source, 1) - 48$

 log_length = source_length
 str.sub(display, source, mark_end + 1, source_length - mark_end - 1)

 if log_source == 0
  log_header = "OUTPUT"
  log_color_primary = 13
  log_color_secondary = 0
 elif log_severity == 0$
  log_header = "INFORMATION"
  log_color_primary = 10
  log_color_secondary = 0
 elif log_severity == 1$
  log_header = "NOTIFICATION"
  log_color_primary = 12
  log_color_secondary = 0
 elif log_severity == 2$
  log_header = "WARNING"
  log_color_primary = 4
  log_color_secondary = 0
 elif log_severity == 4$
  log_header = "ERROR"
  log_color_primary = 2
  log_color_secondary = 12
 else
  log_header = "FATAL"
  log_color_primary = 1
  log_color_secondary = 12

### Step ###

func log_check()
 var head = memory.peek(11284$)
 var distance = (head - log_output_pointer) % 1024
 if !str.len(buffer) & distance & distance < 1023
  log_read(raw, log_output_pointer, LOG_OUTPUT_BASE)
  log_source = 0
  log_crop(raw, buffer)

 if !str.len(buffer)
  var head = memory.peek(12320$)
  var distance = (head - log_error_pointer) % 1024
  if distance & distance < 1023
   log_read(raw, log_error_pointer, LOG_ERROR_BASE)
   log_source = 1
   log_crop(raw, buffer)

func step()
 rng = rng * 25173 + 13849

 log_check()

 # simulate emit error
 if button(7) == 1
  var random_index = rng % str.cap(text_output)
  log.output(text_output[random_index])

 if button(6) == 1
  var kind = rng % 5
  var random_index = rng % str.cap(text_info)
  log.error(text_group_error[kind][random_index], (1 << kind) >> 1)

 # dismiss
 # TODO: prevent passthroguh
 if button(4) == -1 & str.len(buffer)
  if log_source == 0
   log_output_pointer = (log_output_pointer + log_length + 1) && 1023
  else
   log_error_pointer = (log_error_pointer + log_length + 1) && 1023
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
 rect(0, popup_y, DISPLAY_WIDTH, popup_height, log_color_primary)
 text(CENTER_X - ((str.len(log_header) * 4) / 2), popup_y + POPUP_BORDER, log_header, log_color_secondary, log_color_primary)

 # text
 text_wrap(POPUP_BORDER, popup_y + POPUP_BORDER + 8 + POPUP_GAP, buffer, log_color_secondary, log_color_primary, wrap_width)
 # text goes here and take this much space
 # rect(POPUP_BORDER, popup_y + POPUP_BORDER + 8 + POPUP_GAP, wrap_width * 4, line_total * 8, 0, 0)

 # use other color for alpha
 con LOG_COLOR_TRANSPARENT = 15
 alpha(LOG_COLOR_TRANSPARENT, 0)

 # button
 # prefer alternative method for dismiss
 var is_pressed = button(4) > 0

 rect(CENTER_X - (BUTTON_WIDTH / 2), button_y, BUTTON_WIDTH, BUTTON_HEIGHT, log_color_secondary, is_pressed)
 if is_pressed
  text(CENTER_X - 4, button_y, "OK", log_color_primary, LOG_COLOR_TRANSPARENT)
 else
  text(CENTER_X - 4, button_y, "OK", log_color_secondary, LOG_COLOR_TRANSPARENT)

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
