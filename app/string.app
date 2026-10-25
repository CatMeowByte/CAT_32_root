# String Module Test

# Add
str a = "kranken"
str b = "haus"
str buffer_add[8]

# Sub
str c = "loquacious sunfish"
str buffer_sub[8]

# Add self
str d = "staub"
str e = "sauger"
str f[8] = "tinten"
str g = "fisch"

# Sub self
str h = "wasserkocher"

func init()
 string.add(buffer_add, a, b)
 string.sub(buffer_sub, c, 0, 4)
 string.add(d, d, e)
 string.add(f, f, g)
 string.sub(h, h, 6, 6)

func draw()
 video.clear()
 video.text(0, 20, buffer_add, 12) # "krankenhaus"
 video.text(0, 28, buffer_sub, 12) # "loqu"
 video.text(0, 36, d, 12) # "staubsau" = clipped to d size
 video.text(0, 44, f, 12) # "tintenfisch"
 video.text(0, 52, h, 12) # "kocher"