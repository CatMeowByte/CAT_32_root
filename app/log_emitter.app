# Error Emitter
# Emits random log lines for overlay testing
# version: 0.0.0a

### Variable ###

use video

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

var rng = 0
var tick = 0

### Step ###

func step()
 rng = rng * 25173 + 13849
 tick = tick + 1

 # simulate emit output
 if button(7) == -1
  var random_index = rng % str.cap(text_output)
  log.output(text_output[random_index])

 # simulate emit error
 if button(6) == -1
  var kind = rng % 5
  var random_index = rng % str.cap(text_info)
  log.error(text_group_error[kind][random_index], (1 << kind) >> 1)

### Draw ###

con DISPLAY_WIDTH = 120
con DISPLAY_HEIGHT = 160

func draw()
 var y = 0
 while y < DISPLAY_HEIGHT
  var x = 0
  while x < DISPLAY_WIDTH
   var wave_x = math.sin(x * 0.025 + tick * 0.01)
   var wave_y = math.sin(y * 0.018 - tick * 0.008)
   var ripple = math.sin((x + y) * 0.012 + tick * 0.004)
   var color = ((wave_x + wave_y + ripple) * 2 + 8) && 15
   pixel(x, y, color)
   x = x + 1
  y = y + 1
