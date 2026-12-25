# Brick Breaker
# Brick breaker game for CAT-32
# version: 0.0.1a
# developer: Bot

### Module ###

use video # use <spacename>
use math

### Constant ###

# screen and brick grid geometry
con SCREEN_WIDTH = 120 # con <name> = <constant>
con SCREEN_HEIGHT = 160
con BRICK_COLUMNS = 8
con BRICK_ROWS = 4
con BRICK_COUNT = 32
con BRICK_LEFT = 4
con BRICK_WIDTH = 14
con BRICK_HEIGHT = 10
con BRICK_TOP = 20

# paddle and ball motion values
con PADDLE_Y = 148
con PADDLE_HEIGHT = 4
con PADDLE_WIDTH = 28
con BALL_RADIUS = 2
con BALL_SPEED = 3

# motion trail length in ticks
con TRAIL_LENGTH = 3
con TRAIL_CAPACITY = TRAIL_LENGTH * 2

### State ###

# ball position and velocity
var ball_x = 60 # var <name> = <expression>
var ball_y = 120
var ball_vx = 1
var ball_vy = -2

# paddle, score, lives, remaining bricks
var paddle_x = 46
var score = 0
var lives = 3
var bricks_left = 32

### Stripe ###

# numeric stripes: each element holds one 32 bit number = 4 bytes
# bricks[32] takes 32 elements = 128 bytes; value 1 marks live brick
str bricks[32] # str <name>[<capacity>]

# trail history: TRAIL_LENGTH ticks, 2 number elements per tick, 4 bytes each
str trail[TRAIL_CAPACITY]

# string stripe: each character = 1 byte
# score_text[4] takes 4 elements = 16 bytes = 16 character capacity
str score_text[4]

# initialized strings and number lists
str status = "SCORE" # str <name> = <content>
str palette[] = 2, 3, 4, 5, 6, 7 # str <name>[] = <content>

# title takes 8 elements = 32 bytes = 32 character capacity
str title[8] = "BRICK BREAKER" # str <name>[<capacity>] = <content>

### Helper ###

# bare func header form for helper reading global state
func reset_ball # func <name>
 # serve from center above paddle
 ball_x = SCREEN_WIDTH / 2 # <name> = <expression>
 ball_y = PADDLE_Y - 6

 # seed all trail centers with serve position
 var trail_slot = 0
 while trail_slot < TRAIL_CAPACITY # while <expression>
  trail[trail_slot] = ball_x # <stripe>[<index>] = <expression>
  trail[trail_slot + 1] = ball_y
  trail_slot = trail_slot + 2

 # small angle sends ball upward and slightly right
 ball_vx = BALL_SPEED * sin(0.05)
 ball_vy = 0 - BALL_SPEED * cos(0.05)

# default width matches PADDLE_WIDTH constant
func draw_paddle(x, width:28) # func <name>(<params_with_defaults>)
 rect(x, PADDLE_Y, width, PADDLE_HEIGHT, 12) # <expression>

# required parameters carry column and row
func draw_brick(column, row) # func <name>(<params>)
 # locate brick cell in grid
 var cell = row * BRICK_COLUMNS + column

 # cleared cell exits early with bare return
 if bricks[cell] == 0 # if <expression>
  return # return

 # live cell draws palette color by row
 rect(BRICK_LEFT + column * BRICK_WIDTH, BRICK_TOP + row * BRICK_HEIGHT, BRICK_WIDTH - 1, BRICK_HEIGHT - 1, palette[row])

# overlap test returns expression value
func ball_hits_brick(column, row)
 # brick bounds from grid cell
 var brick_x = BRICK_LEFT + column * BRICK_WIDTH
 var brick_y = BRICK_TOP + row * BRICK_HEIGHT

 # horizontal overlap test
 if ball_x + BALL_RADIUS < brick_x
  return 0 # return <expression>
 if ball_x - BALL_RADIUS > brick_x + BRICK_WIDTH
  return 0

 # vertical overlap test
 if ball_y + BALL_RADIUS < brick_y
  return 0
 if ball_y - BALL_RADIUS > brick_y + BRICK_HEIGHT
  return 0

 return 1

# helper with empty parameter list
func update_hud() # func <name>()
 # convert score number into scratch stripe
 str.from_n(score_text, score)

 # draw hud labels across top row
 text(4, 6, status, 12)
 text(44, 6, score_text, 12)
 text(64, 6, title, 12)

### Init ###

func init()
 # whole stripe assignment writes 32 numeric elements = 128 bytes
 bricks = 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 # <stripe> = <content>
 bricks_left = BRICK_COUNT

 # reset score, lives, paddle
 score = 0
 lives = 3
 paddle_x = 46

 # serve ball and refresh hud
 reset_ball()
 update_hud()

### Process ###

func step()
 # stop updates on game over and level clear
 if lives <= 0
  return
 if bricks_left <= 0
  return

 # read left and right button then clamp paddle to screen edges
 if button(2) > 0
  paddle_x = paddle_x - 3
 if button(3) > 0
  paddle_x = paddle_x + 3
 if paddle_x < 0
  paddle_x = 0
 if paddle_x > SCREEN_WIDTH - PADDLE_WIDTH
  paddle_x = SCREEN_WIDTH - PADDLE_WIDTH

 # shift trail history one tick older, then store current ball center
 var trail_pair = TRAIL_LENGTH - 1
 while trail_pair > 0
  trail[trail_pair * 2] = trail[(trail_pair - 1) * 2]
  trail[trail_pair * 2 + 1] = trail[(trail_pair - 1) * 2 + 1]
  trail_pair = trail_pair - 1
 trail[0] = ball_x
 trail[1] = ball_y

 # advance ball by velocity each tick
 ball_x = ball_x + ball_vx
 ball_y = ball_y + ball_vy

 # side wall bounce flips horizontal velocity
 if ball_x < BALL_RADIUS
  ball_x = BALL_RADIUS
  ball_vx = 0 - ball_vx
 if ball_x > SCREEN_WIDTH - BALL_RADIUS
  ball_x = SCREEN_WIDTH - BALL_RADIUS
  ball_vx = 0 - ball_vx

 # top wall bounce flips vertical velocity
 if ball_y < BALL_RADIUS
  ball_y = BALL_RADIUS
  ball_vy = 0 - ball_vy

 # paddle bounce checks falling contact box
 if ball_vy > 0
  if ball_y > PADDLE_Y - BALL_RADIUS
   if ball_y < PADDLE_Y + PADDLE_HEIGHT + BALL_RADIUS
    if ball_x > paddle_x - BALL_RADIUS
     if ball_x < paddle_x + PADDLE_WIDTH + BALL_RADIUS
      # contact point turns into new launch angle
      ball_y = PADDLE_Y - BALL_RADIUS
      var offset = (ball_x - paddle_x) / PADDLE_WIDTH - 0.5
      var angle = offset * 0.3
      ball_vx = BALL_SPEED * sin(angle)
      ball_vy = 0 - BALL_SPEED * cos(angle)

 # brick scan uses nested row and column loops
 var hit = 0
 var row = 0
 while row < BRICK_ROWS
  var column = 0
  while column < BRICK_COLUMNS
   var cell = row * BRICK_COLUMNS + column

   # cleared brick advances column and continues scan
   if bricks[cell] == 0
    column = column + 1
    continue # continue

   # brick contact clears cell, scores, and breaks inner scan
   if ball_hits_brick(column, row) > 0
    bricks[cell] = 0
    bricks_left = bricks_left - 1
    score = score + 10
    hit = 1
    ball_vy = 0 - ball_vy
    break # break

   column = column + 1

  # outer scan breaks when inner scan found hit
  if hit > 0
   break

  row = row + 1

 # ball passing bottom edge costs one life and resets serve
 if ball_y > SCREEN_HEIGHT + BALL_RADIUS
  lives = lives - 1
  reset_ball()

 # refresh hud after state changes
 update_hud()

### Draw ###

func draw()
 # clear screen before rendering current state
 clear(0)

 if lives <= 0
  text(42, 76, "GAME OVER", 2)
 elif bricks_left <= 0 # elif <expression>
  text(38, 76, "LEVEL CLEAR", 4)
 else # else
  # draw live brick grid
  var row = 0
  while row < BRICK_ROWS
   var column = 0
   while column < BRICK_COLUMNS
    draw_brick(column, row)
    column = column + 1
   row = row + 1

  # draw paddle and ball
  draw_paddle(paddle_x)

  # draw trail segments from oldest center to ball
  var trail_slot = 0
  while trail_slot < TRAIL_CAPACITY - 2
   line(trail[trail_slot], trail[trail_slot + 1], trail[trail_slot + 2], trail[trail_slot + 3], 14)
   trail_slot = trail_slot + 2
  line(trail[TRAIL_CAPACITY - 2], trail[TRAIL_CAPACITY - 1], ball_x, ball_y, 14)
  circle(ball_x, ball_y, BALL_RADIUS, 12)

 # refresh hud after drawing play state
 update_hud()
