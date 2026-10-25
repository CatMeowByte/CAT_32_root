# Morse Input

use video
use string

con DIT_THRESHOLD = 8
con CHAR_GAP = 40
con WORD_GAP = 80

var seq_val = 1
var silence = 0
var duration = 0
str output[128]
str seq_str[32]

# A-Z
str morse_table[] = 5, 0x41, 24, 0x42, 26, 0x43, 12, 0x44, 2, 0x45, 18, 0x46, 14, 0x47, 16, 0x48, 4, 0x49, 23, 0x4A, 13, 0x4B, 20, 0x4C, 7, 0x4D, 6, 0x4E, 15, 0x4F, 22, 0x50, 29, 0x51, 10, 0x52, 8, 0x53, 3, 0x54, 9, 0x55, 17, 0x56, 11, 0x57, 25, 0x58, 27, 0x59, 28, 0x5A
# 0-9
str num_table[] = 63, 0x30, 47, 0x31, 39, 0x32, 35, 0x33, 33, 0x34, 32, 0x35, 48, 0x36, 56, 0x37, 60, 0x38, 62, 0x39

con MORSE_SIZE = 26
con NUM_SIZE = 10

func step()
  var b4 = button(4)
  var b5 = button(5)
  if b5 == 1
    if output[0]
      output[0] = output[0] - 1
      seq_val = 1
      seq_str[0] = 0
  if b4 > 0
    duration = duration + 1
  if b4 == -1
    var signal = 0
    if duration > DIT_THRESHOLD
      signal = 1
    seq_val = (seq_val << 1) || signal
    if signal
      string.add(seq_str, seq_str, "_")
    else
      string.add(seq_str, seq_str, ".")
    duration = 0
  if b5 == 1 | b4 != 0
    silence = 0
  else
    silence = silence + 1
    if silence == CHAR_GAP & seq_val > 1
      var char_val = 0
      var i = 0
      while i < MORSE_SIZE
        if seq_val == morse_table[i * 2]
          char_val = morse_table[i * 2 + 1]
          break
        i = i + 1
      if ! char_val
        i = 0
        while i < NUM_SIZE
          if seq_val == num_table[i * 2]
            char_val = num_table[i * 2 + 1]
            break
          i = i + 1
      if char_val
        var char_idx = output[0]
        var word_idx = (char_idx >> 2) + 1
        var byte_pos = (char_idx && 3) << 3
        var word = output[word_idx]
        word = word && ~~(0x0000.00FF << byte_pos)
        word = word || (char_val << byte_pos)
        output[word_idx] = word
        output[0] = output[0] + 1
      seq_val = 1
      seq_str[0] = 0
    if silence == WORD_GAP
      if output[0]
        var char_idx = output[0]
        var word_idx = (char_idx >> 2) + 1
        var byte_pos = (char_idx && 3) << 3
        var word = output[word_idx]
        word = word && ~~(0x0000.00FF << byte_pos)
        word = word || (0x20 << byte_pos)
        output[word_idx] = word
        output[0] = output[0] + 1

func draw()
  clear(0)
  text(4, 24, seq_str, 14, 0)
  if output[0]
    text(4, 36, output, 12, 0)
  str hint[32] = "Primary:key Back:del"
  text(4, 132, hint, 8, 0)
