# Raw Integer Metic Test

# this one folded by the tokenizer
# = 15$
see(2$ * 7.5)

var foo = 0
var bar = 0

# somehow this is correct?
# = 17$
foo = 4$
bar = 4.25
see(foo * bar)

# = ?
foo = 2$
bar = 6$
see(foo * bar)