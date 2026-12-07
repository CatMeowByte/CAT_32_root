# Mandelbrot

use video

con WIDTH = 120
con HEIGHT = 160
con SAMPLE_TOTAL = WIDTH * HEIGHT
con MAX_ITER = 96 # max
con BAILOUT = 4
con PASS_TOTAL = 6
con CELLS_PER_TICK = 32
con SPAN_DEFAULT = 1.6
con SPAN_MAX = 4

str cell_table[] = 40, 20, 10, 5, 2, 1
str sample_cache[19200 / 4] = b""
str.len(sample_cache, 19200)

var cache_base = str.address(sample_cache)

var cache_fill = 0
while cache_fill < SAMPLE_TOTAL
 memory.poke(cache_base + cache_fill, 0$)
 cache_fill = cache_fill + 1

var center_x_hi = 0
var center_x_lo = 0$
var center_y_hi = 0
var center_y_lo = 0$
var span_hi = SPAN_DEFAULT
var span_lo = 0
var pass_index = 0
var cell_size = 40
var cell_across = 3
var cell_down = 4
var cell_cursor = 0
var done = 0
var cell_side = 4
var cell_bits = 2
var cell_x = 0
var cell_y = 0
var mul_hi = 0
var mul_lo = 0$

func wide_multiply(ah, al, bh, bl)
 mul_hi = ah*bh
 mul_lo = ah*bl + al*bh

func bulb_inside(px, py)
 var dx = px + 1
 if dx*dx + py*py <= 0.0625
  return 1
 var x = px - 0.25
 var y2 = py*py
 var q = x*x + y2
 if q*(q + x) <= 0.25*y2
  return 1
 return 0

func sample_pixel(px, py)
 var slot = py*WIDTH + px
 if str.char(sample_cache, slot)
  return pixel(px, py)
 wide_multiply(span_hi, span_lo, (px + 0.5)*2/WIDTH - 1, 0)
 var cr_hi = center_x_hi + mul_hi
 var cr_lo = center_x_lo + mul_lo
 wide_multiply(span_hi, span_lo, (py + 0.5)*2/WIDTH - 1, 0)
 var ci_hi = center_y_hi + mul_hi
 var ci_lo = center_y_lo + mul_lo
 var color = 0
 if bulb_inside(cr_hi, ci_hi) == 0
  var zx_hi = 0
  var zx_lo = 0$
  var zy_hi = 0
  var zy_lo = 0$
  var i = 0
  while i < MAX_ITER
   wide_multiply(zx_hi, zx_lo, zx_hi, zx_lo)
   var square_x_hi = mul_hi
   var square_x_lo = mul_lo
   wide_multiply(zy_hi, zy_lo, zy_hi, zy_lo)
   var square_y_hi = mul_hi
   var square_y_lo = mul_lo
   if square_x_hi + square_y_hi > BAILOUT
    break
   wide_multiply(zx_hi, zx_lo, zy_hi, zy_lo)
   var zx_next_hi = square_x_hi - square_y_hi + cr_hi
   var zx_next_lo = square_x_lo - square_y_lo + cr_lo
   var zy_next_hi = 2*mul_hi + ci_hi
   var zy_next_lo = 2*mul_lo + ci_lo
   zx_hi = zx_next_hi
   zx_lo = zx_next_lo
   zy_hi = zy_next_hi
   zy_lo = zy_next_lo
   i = i + 1
  if i < MAX_ITER
   color = (i % 15) + 1
 memory.poke(cache_base + slot, 1$)
 pixel(px, py, color)
 return color

func load_pass()
 cell_size = cell_table[pass_index]
 cell_across = WIDTH / cell_size
 cell_down = HEIGHT / cell_size
 cell_side = 1
 cell_bits = 0
 while cell_side < cell_across
  cell_side = cell_side * 2
  cell_bits = cell_bits + 1
 while cell_side < cell_down
  cell_side = cell_side * 2
  cell_bits = cell_bits + 1
 cell_cursor = 0

func bayer_cell(rank, bits)
 cell_x = 0
 cell_y = 0
 var scale = 1
 var weight = 1
 var step = 0
 while step < bits
  var group = (rank - (rank % scale)) / scale
  var pair = group % 4
  var low = pair % 2
  var upper = (pair - low) / 2
  cell_x = cell_x + ((upper + low) % 2) * weight
  cell_y = cell_y + low * weight
  scale = scale * 4
  weight = weight * 2
  step = step + 1

func clear_cache()
 var index = 0
 while index < SAMPLE_TOTAL
  memory.poke(cache_base + index, 0$)
  index = index + 1
 pass_index = 0
 done = 0
 load_pass()

func refine()
 var painted = 0
 while painted < CELLS_PER_TICK
  if done
   return
  if cell_cursor >= cell_side*cell_side
   pass_index = pass_index + 1
   if pass_index >= PASS_TOTAL
    done = 1
    return
   load_pass()
  bayer_cell(cell_cursor, cell_bits)
  cell_cursor = cell_cursor + 1
  if cell_x < cell_across
   if cell_y < cell_down
    rect(cell_x*cell_size, cell_y*cell_size, cell_size, cell_size, sample_pixel(cell_x*cell_size, cell_y*cell_size), 1)
    painted = painted + 1

func step()
 alpha(0, 1)
 wide_multiply(span_hi, span_lo, 0.25, 0)
 var pan_hi = mul_hi
 var pan_lo = mul_lo

 if button(0) == 1
  center_y_hi = center_y_hi - pan_hi
  center_y_lo = center_y_lo - pan_lo
  clear_cache()

 if button(1) == 1
  center_y_hi = center_y_hi + pan_hi
  center_y_lo = center_y_lo + pan_lo
  clear_cache()

 if button(2) == 1
  center_x_hi = center_x_hi - pan_hi
  center_x_lo = center_x_lo - pan_lo
  clear_cache()

 if button(3) == 1
  center_x_hi = center_x_hi + pan_hi
  center_x_lo = center_x_lo + pan_lo
  clear_cache()

 if button(7) == 1
  if (span_hi > 0) | (span_lo > 16)
   wide_multiply(span_hi, span_lo, 0.75, 0)
   span_hi = mul_hi
   span_lo = mul_lo
   clear_cache()

 if button(6) == 1
  if span_hi < SPAN_MAX
   wide_multiply(span_hi, span_lo, 1.3333, 0)
   span_hi = mul_hi
   span_lo = mul_lo
   clear_cache()

 if button(4) == 1
  center_x_hi = 0
  center_x_lo = 0$
  center_y_hi = 0
  center_y_lo = 0$
  span_hi = SPAN_DEFAULT
  span_lo = 0
  clear_cache()

 refine()
