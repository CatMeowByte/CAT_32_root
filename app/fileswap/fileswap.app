  # File Swap Test
  # read number after first line, add tick since last press, write back

  use video

  str file_path[6] = "/app/fileswap/a.txt"
  str number_raw[3]
  str number_text[3]

  var number_offset = 0
  var tick_count = 0
  var flash_frame = 0
  var value = 0

  func init()
   tick_count = 0
   flash_frame = 0
   number_offset = filesystem.read_line(number_raw, file_path, 0$)

  func step()
   tick_count = tick_count + 1
   if button(4) == 1
    flash_frame = 2
    filesystem.read_line(number_raw, file_path, number_offset)
    value = string.to_n(number_raw) + tick_count
    string.from_n(number_text, value)
    tick_count = 0
    filesystem.delete(file_path, number_offset, number_raw[0] >> 16)
    filesystem.write(number_text, file_path, number_offset, number_text[0] >> 16, 1)

  func draw()
   if flash_frame > 0
    clear(12)
    flash_frame = flash_frame - 1
   else
    clear(0)
   string.from_n(number_text, tick_count)
   text(4, 20, "tick", 3, 0)
   text(28, 20, number_text, 4, 0)
   string.from_n(number_text, value)
   text(4, 30, "value", 7, 0)
   text(28, 30, number_text, 6, 0)