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
str line[LINE_WIDTH_MAX / 4]

str token[TOKEN_COUNT_MAX]
var token_count = 0

 # 2d stripe generator
 con token_raw_stride = TOKEN_WIDTH_MAX / 4 + 1
 str token_raw[TOKEN_COUNT_MAX * token_raw_stride]
 var token_raw_base = token_raw + 1
 var i = TOKEN_COUNT_MAX
 while i
  i = i - 1
  token_raw[i * token_raw_stride] = TOKEN_WIDTH_MAX / 4
  token[i] = token_raw_base
  token_raw_base = token_raw_base + token_raw_stride

### Iterator ###

func iterate_character_in_line(line_length)
 var token_start = 0
 var token_end = 0
 token_count = 0

 while token_end <= line_length
  if token_end == line_length | str.char(line, token_end) == 32$
   if token_end - token_start
    str.sub(token[token_count], line, token_start, token_end - token_start)
    token_count = token_count + 1
   token_start = token_end + 1
  token_end = token_end + 1

 #log.output(line)
 #filesystem.write(line, destination, filesystem.size(destination))
 #filesystem.write(x"0A", destination, filesystem.size(destination))

func token_out()
 var i = 0

 log.out("[")
 while i < token_count
  if i
   log.out(" ")
  log.out("`")
  log.out(token[i])
  log.out("`")
  i = i + 1
 log.output("]")

func iterate_line_in_file(source_size)
 var line_offset = 0$
 while line_offset < source_size
  line_offset = filesystem.read_line(line, source, line_offset)
  iterate_character_in_line(str.len(line))
  token_out()

### Init ###

func init()
 filesystem.remove(destination)
 filesystem.create(destination)

 iterate_line_in_file(filesystem.size(source))

### Draw ###

func draw()
 video.clear(0)