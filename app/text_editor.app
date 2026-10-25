# Text Editor
# only a concept
# version: 0.0.0a

# the screen maximum dimension is 120x160 # TODO: maybe top and bottom bar should be overlay so the app can get as much space
# text is 4x8
# so that get at most 30x20 character
# have a str of str that stores 20x255
# 255 character is insane ceiling for a single line
# and for the buffer read if a file. store to the first line, encounter newline, store to second.. so on
# so the str data is already organized line per line data
# drawing with x and y window with no line wrap is easy because it can be mapped to the character in data

# though consider reading until encounter space if want to syntax highlight
# or maybe syntax highlight can be turned into another structured data!
# or to limit the syntax highlight to the highlighted line

# my vision is currently to have two window

# first window show the minimap so that can see where the view is
# character only shown as dot or lines

# second window is the actual text view
# so narrow because only at most 30x10
# crazy narrow

# maybe a button can be use to be context switch between text view or map view