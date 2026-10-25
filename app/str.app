# Str Test

str number = 0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55
str text = "Hi, all!"
str text2 = s"The Quick Brown Fox"
str bin = b"
 00010011
 11110000
 00111111
 11111111
"
str hex = x"
BA DC FE 00
10 32 54 76
"

# str bin0 = b"001"
# str hex0 = x"AB C"
# str what = r"This is invalid!"

# base data
see(number[0])
see(number[10])
see(text[0])
see(text[1])
see(text2[0])
see(text2[2])
see(bin[0])
see(bin[1])
see(hex[0])
see(hex[1])

see(0xFFFF.FFFF) # separator

# validation
see(number[0] == 0)
see(number[10] == 55)
see(text[0] == 8)
see(text[1] == 0x202C.6948)
see(text2[0] == 19)
see(text2[2] == 0x6369.7551)
see(bin[0] == 4)
see(bin[1] == 0xFF3F.F013)
see(hex[0] == 8)
see(hex[1] == 0x00FE.DCBA)
see(hex[2] == 0x7654.3210)

see(0xFFFF.FFFF) # separator

# assignment
str ign = "foo"
ign = "bar"
see(ign[1])
see(ign[1] == 0x0072.6162)