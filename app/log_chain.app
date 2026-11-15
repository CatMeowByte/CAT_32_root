# Chaining Log Test

str name = "Cat"
var coin = 42
str temp[1]

log.output("Hi, all!")

log.out("Hi, ")
log.output(name)

log.out("has ")
log.out(str.from_n(temp, coin))
log.output(" credits")

# peek raw log data
var address = 11296$
var i = 0
while i < 8
 see(memory.peek(address))
 address = address + 4$
 i = i + 1