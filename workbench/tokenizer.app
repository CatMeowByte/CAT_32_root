# Tokenizer
# Tokenize .PAW file into .KIT
# version: 0.0.0freeze

### Configuration ###

con LINE_WIDTH_MAX = 256
con TOKEN_COUNT_MAX = 128
con TOKEN_WIDTH_MAX = 32

### Variable ###

# source
str source = "/workbench/blink.paw"
str destination = "/workbench/blink.kit"

# buffer
# only works on current line
str line[LINE_WIDTH_MAX / 4]
var line_number = 0
var line_scope = 0

str token[TOKEN_COUNT_MAX]
var token_count = 0

 # 2d stripe generator
 # generate inner stripe of token stripe
 con token_raw_stride = TOKEN_WIDTH_MAX / 4 + 1
 str token_raw[TOKEN_COUNT_MAX * token_raw_stride]
 var token_raw_base = token_raw + 1
 var i = TOKEN_COUNT_MAX
 while i
  i = i - 1
  token_raw[i * token_raw_stride] = TOKEN_WIDTH_MAX / 4
  token[i] = token_raw_base
  token_raw_base = token_raw_base + token_raw_stride

str tmpn[3] # temporary number to string buffer. can fit 12 digits enough for dot and negative sign

### Iterator ###

func token_out()
 log.out("[")
 log.out(str.from_n(tmpn, line_number))
 log.out(":")
 log.out(str.from_n(tmpn, line_scope))
 log.out("] [")

 var i = 0
 while i < token_count
  if i
   log.out(" ")
  log.out("`")
  log.out(token[i])
  log.out("`")
  i = i + 1

 log.output("]")

func iterate_character_in_line(line_length)
 # character walk mode
 # con MODE_UNKNOWN = 0
 con MODE_SCOPE = 2390 # line start
 con MODE_WORD = 2943 # any word
 # con MODE_NUMBER = 7882

 var mode = MODE_SCOPE

 var token_start = 0
 var token_end = 0

 var character = 0$
 var character_previous = 0$

 # reset
 line_scope = 0
 token_count = 0

 while token_end <= line_length
  character = str.char(line, token_end)

  # unset for closure
  if token_end == line_length
   character = 0

  # comment
  if character == 35$ # '#' hash
   return 0

  elif mode == MODE_SCOPE
   # blank
   if !character
    return 0

   # scope
   elif character == 32$ # ` ` space
    line_scope = line_scope + 1
    token_start = token_start + 1

   # word
   elif (character >= 65$ & character <= 90$) | (character >= 97$ & character <= 122$) | character == 95$ | character == 46$ # 'A' to 'Z', 'a' to 'z', '_', '.'
    mode = MODE_WORD

   # number and symbol
   else
    log.err("[", 4)
    log.err(str.from_n(tmpn, line_number), 4)
    log.err(":", 4)
    log.err(str.from_n(tmpn, token_end + 1), 4)
    log.err("] ", 4)
    log.error("Invalid line expression", 4) # FIXME: severity should be only set on error closure whereas err has default 0 which will be overriden
    return 1

  elif mode == MODE_WORD

   # NOTICE: this just a cheap space separated token split placeholder logic
   if token_end == line_length | str.char(line, token_end) == 32$
    if token_end - token_start
     str.sub(token[token_count], line, token_start, token_end - token_start)
     token_count = token_count + 1
    token_start = token_end + 1

  token_end = token_end + 1

 #log.output(line)
 #filesystem.write(line, destination, filesystem.size(destination))
 #filesystem.write(x"0A", destination, filesystem.size(destination))

func iterate_line_in_file(source_size)
 var line_offset = 0$
 while line_offset < source_size
  line_offset = filesystem.read_line(line, source, line_offset)
  line_number = line_number + 1

  var error = iterate_character_in_line(str.len(line))
  if error
   return

  if token_count
   token_out()

### Init ###

func init()
 filesystem.remove(destination)
 filesystem.create(destination)

 iterate_line_in_file(filesystem.size(source))

### Draw ###

func draw()
 video.clear(0)