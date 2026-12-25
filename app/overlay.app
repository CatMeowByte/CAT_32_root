# Overlay
# Show button press and dismissable popup. Toggleable by commenting the function in step() and draw()
# version: 0.0.0a

### Configuration ###

con IS_SHOW_POPUP_OUTPUT = 0
con IS_SHOW_POPUP_ERROR = 1

### Variable ###

use video

con GENERIC_DISPLAY_WIDTH = 120
con GENERIC_DISPLAY_HEIGHT = 160
con GENERIC_CENTER_X = GENERIC_DISPLAY_WIDTH / 2

con BUTTON_WIDTH = 32
con BUTTON_HEIGHT = 8

con POPUP_BORDER = 4 # 1 character for left and right side, 4 pixel on top and bottom side
con POPUP_GAP = 4 # space between header and content and button
con POPUP_OUTPUT_BASE = 11296$
con POPUP_ERROR_BASE = 12332$
con POPUP_COLOR_TRANSPARENT = 15
con POPUP_BUTTON_DISMISS = 11168$
con POPUP_SOURCE_OUTPUT = 0
con POPUP_SOURCE_ERROR = 1

# button
var button_is_home_held = 0
var button_checker_flip = 0

# popup
var popup_is_active = 0
str popup_buffer[128]

var popup_output_pointer = memory.peek(POPUP_OUTPUT_BASE - 4$) # points to line start # increase each dismiss
var popup_error_pointer = memory.peek(POPUP_ERROR_BASE - 4$)

var popup_source = 0
var popup_color_primary = 13
var popup_color_secondary = 0

str popup_header[4]

var popup_process = 0$
var popup_severity = 0$
var popup_length = 0$
var popup_button_previous = -1
var popup_is_button_pressed = 0

### Button ###

func button_draw_pixel(button_id, button_x, button_y)
 var button_state = button(button_id)
 var button_color = 14
 if button_state == -1
  button_color = 15
 elif button_state == 1
  button_color = 12
 elif button_state > 1
  button_color = 13
 pixel(button_x, button_y, button_color)

func button_box_draw()
 button_draw_pixel(0, 3, 154)
 button_draw_pixel(1, 3, 158)
 button_draw_pixel(2, 1, 156)
 button_draw_pixel(3, 5, 156)
 button_draw_pixel(5, 3, 156)

 button_draw_pixel(4, 118, 158)

 button_draw_pixel(6, 1, 1)
 button_draw_pixel(7, 118, 1)

 # hold
 if button_is_home_held
  # checkerboard pattern
  alpha(0, 1)
  var button_y = 0
  while button_y < GENERIC_DISPLAY_HEIGHT
   var button_x = 0
   while button_x < GENERIC_DISPLAY_WIDTH
    if (button_x + button_y + button_checker_flip) % 2 == 0
     pixel(button_x, button_y, 0)
    button_x = button_x + 1
   button_y = button_y + 1

  # alternate pattern
  button_checker_flip = !button_checker_flip

  # info
  text(16, 76, "Return to File Manager", 12, 0)

func button_check()
 var button_primary = button(4)
 var button_secondary = button(5)
 var button_context = button(6)
 var button_trigger = button(7)

 if !popup_is_active & button_primary > 1 & button_secondary > 1 & button_context > 1 & button_trigger > 1
  button_is_home_held = 1

 if button_is_home_held & button_primary <= 0 & button_secondary <= 0 & button_context <= 0 & button_trigger <= 0
  button_is_home_held = 0
  run("/app/file_manager.app")

### Popup ###

# circular buffer read line
func popup_read(popup_destination, popup_pointer, popup_base)
 var popup_address = str.address(popup_destination)
 var popup_count = 0$
 var popup_cursor = popup_pointer >> 16
 while ((memory.peek(popup_base + popup_cursor) && 255$) != 10$)
  memory.copy(popup_base + popup_cursor, popup_address + popup_count, 1$)
  popup_cursor = (popup_cursor + 1$) && 1023$
  popup_count = popup_count + 1$
 str.len(popup_destination, popup_count << 16)

func popup_crop(popup_source_text, popup_display)
 con POPUP_SEVERITY_INFORMATION = 0$
 con POPUP_SEVERITY_NOTIFICATION = 1$
 con POPUP_SEVERITY_WARNING = 2$
 con POPUP_SEVERITY_ERROR = 4$
 con POPUP_SEVERITY_FATAL = 8$
 var popup_mark_end = 0
 var popup_source_length = str.len(popup_source_text)

 while popup_mark_end < popup_source_length & str.char(popup_source_text, popup_mark_end) != 32$
  popup_mark_end = popup_mark_end + 1

 popup_process = str.char(popup_source_text, 0) - 48$
 popup_severity = POPUP_SEVERITY_INFORMATION
 if popup_mark_end > 1
  popup_severity = str.char(popup_source_text, 1) - 48$

 popup_length = popup_source_length
 str.sub(popup_display, popup_source_text, popup_mark_end + 1, popup_source_length - popup_mark_end - 1)

 if popup_source == POPUP_SOURCE_OUTPUT
  popup_header = "OUTPUT"
  popup_color_primary = 13
  popup_color_secondary = 0
 elif popup_severity >= POPUP_SEVERITY_FATAL
  popup_header = "FATAL"
  popup_color_primary = 1
  popup_color_secondary = 12
 elif popup_severity >= POPUP_SEVERITY_ERROR
  popup_header = "ERROR"
  popup_color_primary = 2
  popup_color_secondary = 12
 elif popup_severity >= POPUP_SEVERITY_WARNING
  popup_header = "WARNING"
  popup_color_primary = 4
  popup_color_secondary = 0
 elif popup_severity >= POPUP_SEVERITY_NOTIFICATION
  popup_header = "NOTIFICATION"
  popup_color_primary = 12
  popup_color_secondary = 0
 else
  popup_header = "INFORMATION"
  popup_color_primary = 10
  popup_color_secondary = 0

func popup_check()
 if popup_is_active
  return

 var popup_head = 0
 var popup_distance = 0
 var popup_pointer = 0
 var popup_base = 0

 if IS_SHOW_POPUP_OUTPUT
  popup_pointer = popup_output_pointer
  popup_head = memory.peek(POPUP_OUTPUT_BASE - 12$)
  popup_distance = (popup_head - popup_pointer) % 1024
  if popup_distance & popup_distance < 1023
   popup_source = POPUP_SOURCE_OUTPUT
   popup_base = POPUP_OUTPUT_BASE

 if IS_SHOW_POPUP_ERROR & !popup_base
  popup_pointer = popup_error_pointer
  popup_head = memory.peek(POPUP_ERROR_BASE - 12$)
  popup_distance = (popup_head - popup_pointer) % 1024
  if popup_distance & popup_distance < 1023
   popup_source = POPUP_SOURCE_ERROR
   popup_base = POPUP_ERROR_BASE

 if !popup_base
  return

 popup_read(popup_buffer, popup_pointer, popup_base)
 popup_crop(popup_buffer, popup_buffer)

 popup_is_active = 1
 popup_is_button_pressed = 0
 popup_button_previous = button(4)

func popup_dismiss()
 var popup_button_current = button(4)

 if popup_is_active
  if popup_button_previous <= 0 & popup_button_current > 0
   popup_is_button_pressed = 1

  if popup_is_button_pressed & popup_button_current <= 0
   if popup_source == POPUP_SOURCE_OUTPUT
    popup_output_pointer = (popup_output_pointer + popup_length + 1) && 1023
   else
    popup_error_pointer = (popup_error_pointer + popup_length + 1) && 1023
   str.len(popup_buffer, 0)
   popup_is_active = 0
   popup_is_button_pressed = 0

  memory.poke4(POPUP_BUTTON_DISMISS, 0)
 else
  popup_is_button_pressed = 0

 popup_button_previous = popup_button_current

# draw text with word wrap
func popup_text_wrap(popup_x, popup_y, popup_text, popup_foreground, popup_background:0, popup_wrap:0)
 if popup_wrap <= 0
  text(popup_x, popup_y, popup_text, popup_foreground, popup_background)
  return

 str popup_line[8]
 var popup_line_start = 0
 var popup_word_start = 0

 var popup_position = 0
 while popup_position <= str.len(popup_text)
  if popup_position == str.len(popup_text) | str.char(popup_text, popup_position) == 32$
   if popup_position - popup_line_start > popup_wrap
    str.sub(popup_line, popup_text, popup_line_start, popup_word_start - popup_line_start)
    text(popup_x, popup_y, popup_line, popup_foreground, popup_background)
    popup_y = popup_y + 8
    popup_line_start = popup_word_start
   popup_word_start = popup_position + 1
  popup_position = popup_position + 1

 str.sub(popup_line, popup_text, popup_line_start, str.len(popup_text) - popup_line_start)
 text(popup_x, popup_y, popup_line, popup_foreground, popup_background)

func popup_wrap_count(popup_text, popup_wrap)
 var popup_line_start = 0
 var popup_word_start = 0
 var popup_total = 1
 var popup_position = 0
 while popup_position <= str.len(popup_text)
  if popup_position == str.len(popup_text) | str.char(popup_text, popup_position) == 32$
   if popup_position - popup_line_start > popup_wrap
    popup_total = popup_total + 1
    popup_line_start = popup_word_start
   popup_word_start = popup_position + 1
  popup_position = popup_position + 1
 return popup_total

func popup_draw()
 if !popup_is_active
  return

 var popup_wrap_width = (GENERIC_DISPLAY_WIDTH / 4) - 2
 var popup_line_total = popup_wrap_count(popup_buffer, popup_wrap_width)
 var popup_height = (POPUP_BORDER * 2) + 8 + (POPUP_GAP * 2) + BUTTON_HEIGHT + (popup_line_total * 8)
 var popup_y = (GENERIC_DISPLAY_HEIGHT - popup_height) / 2
 var popup_button_y = popup_y + popup_height - POPUP_BORDER - BUTTON_HEIGHT

 # enable black
 alpha(0, 1)

 # popup
 rect(0, popup_y, GENERIC_DISPLAY_WIDTH, popup_height, popup_color_primary)
 text(GENERIC_CENTER_X - ((str.len(popup_header) * 4) / 2), popup_y + POPUP_BORDER, popup_header, popup_color_secondary, popup_color_primary)

 # text
 popup_text_wrap(POPUP_BORDER, popup_y + POPUP_BORDER + 8 + POPUP_GAP, popup_buffer, popup_color_secondary, popup_color_primary, popup_wrap_width)
 # text goes here and take this much space
 # rect(POPUP_BORDER, popup_y + POPUP_BORDER + 8 + POPUP_GAP, popup_wrap_width * 4, popup_line_total * 8, 0, 0)

 # use other color for alpha
 alpha(POPUP_COLOR_TRANSPARENT, 0)

 # button
 # prefer alternative method for dismiss
 var popup_is_pressed = button(4) > 0

 rect(GENERIC_CENTER_X - (BUTTON_WIDTH / 2), popup_button_y, BUTTON_WIDTH, BUTTON_HEIGHT, popup_color_secondary, popup_is_pressed)
 if popup_is_pressed
  text(GENERIC_CENTER_X - 4, popup_button_y, "OK", popup_color_primary, POPUP_COLOR_TRANSPARENT)
 else
  text(GENERIC_CENTER_X - 4, popup_button_y, "OK", popup_color_secondary, POPUP_COLOR_TRANSPARENT)

### Event ###

func step()
 button_check()
 popup_check()
 popup_dismiss()

func draw()
 button_box_draw()
 popup_draw()
