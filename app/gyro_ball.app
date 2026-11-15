# Gyro Ball
# Tilt device to lead ball to hole
# version: 0.1

### Variable ###

use video

con DISPLAY_W = 120
con DISPLAY_H = 160
con WALL_THICKNESS = 2
con SHADOW = 1

con COLOR_FLOOR = 13
con COLOR_WALL = 4
con COLOR_BALL = 2
con COLOR_BALL_HIGHLIGHT = 12
con COLOR_SHADOW = 14
con COLOR_HOLE = 15

con TILT_SCALE = 0.1
con FRICTION = 0.98
con LEAN_SCALE = 9.80665 / 30

var lean_x = 0

var ball_x = DISPLAY_W / 2
var ball_y = DISPLAY_H / 2
var ball_vx = 0
var ball_vy = 0
var ball_size = 3

var hole_x = 32
var hole_y = 32
var hole_size = 5

var rng_state = 1

### Step ###

func prng()
 rng_state = (rng_state * 7.1 + 3.7) % 1
 return rng_state

func step()
 var gyro_y = memory.peek(11200$)
 var accel_z = memory.peek(11192$)

 lean_x = lean_x + gyro_y * LEAN_SCALE
 ball_vx = ball_vx + lean_x * TILT_SCALE
 ball_vy = ball_vy - accel_z * TILT_SCALE
 ball_vx = ball_vx * FRICTION
 ball_vy = ball_vy * FRICTION
 ball_x = ball_x + ball_vx
 ball_y = ball_y + ball_vy

 if ball_x < WALL_THICKNESS + ball_size
  ball_x = WALL_THICKNESS + ball_size
  ball_vx = -ball_vx
 if ball_x > DISPLAY_W - WALL_THICKNESS - ball_size
  ball_x = DISPLAY_W - WALL_THICKNESS - ball_size
  ball_vx = -ball_vx
 if ball_y < WALL_THICKNESS + ball_size
  ball_y = WALL_THICKNESS + ball_size
  ball_vy = -ball_vy
 if ball_y > DISPLAY_H - WALL_THICKNESS - ball_size
  ball_y = DISPLAY_H - WALL_THICKNESS - ball_size
  ball_vy = -ball_vy

 if math.hypot(ball_x - hole_x, ball_y - hole_y) < hole_size
  ball_x = DISPLAY_W / 2
  ball_y = DISPLAY_H / 2
  ball_vx = 0
  ball_vy = 0
  hole_x = (WALL_THICKNESS + hole_size) + prng() * (DISPLAY_W - (WALL_THICKNESS + hole_size) * 2)
  hole_y = (WALL_THICKNESS + hole_size) + prng() * (DISPLAY_H - (WALL_THICKNESS + hole_size) * 2)

### Draw ###

func draw()
 clear(0)

 # wall
 rect(0, 0, DISPLAY_W, DISPLAY_H, COLOR_WALL, 1)
 rect(WALL_THICKNESS, WALL_THICKNESS, DISPLAY_W - (WALL_THICKNESS * 2), DISPLAY_H - (WALL_THICKNESS * 2), COLOR_FLOOR, 1)

 # wall shadow
 rect(WALL_THICKNESS, WALL_THICKNESS, DISPLAY_W - (WALL_THICKNESS * 2), SHADOW, COLOR_SHADOW, 1)
 rect(DISPLAY_W - WALL_THICKNESS - SHADOW, WALL_THICKNESS, SHADOW, DISPLAY_H - (WALL_THICKNESS * 2), COLOR_SHADOW, 1)

 # ball shadow
 circle(ball_x - SHADOW, ball_y + SHADOW, ball_size, COLOR_SHADOW, 1)

 # hole
 circle(hole_x, hole_y, hole_size, COLOR_HOLE, 1)

 # ball
 circle(ball_x, ball_y, ball_size, COLOR_BALL, 1)
 pixel(ball_x + (ball_size / 2), ball_y - (ball_size / 2), COLOR_BALL_HIGHLIGHT)
