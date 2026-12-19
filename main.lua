local cupid = require("cupid")

local WIDTH, HEIGHT = 1280, 720
local player =  {x = 120, y = 600, w = 35, h = 35, speed = 150, speed1 = 150, speed2 = 500}
local walls = {
  {x = 0, y = 0, w = WIDTH, h = 40},
  {x = 0, y = HEIGHT - 40, w = WIDTH, h = 40},
  {x = 0, y = 0, w = 40, h = HEIGHT},
  {x = WIDTH - 40, y = 0, w = 40, h = HEIGHT},

  {x = 200, y = 200, w = 40, h = 350},
  {x = 400, y = 320, w = 40, h = 400},
  {x = 600, y = 320, w = 40, h = 220},
  {x = 810, y = 180, w = 40, h = 220},
  {x = 1030, y = 300, w = 40, h = 220},

  {x = 400, y = 150, w = 450, h = 40},
  {x = 600, y = 520, w = 450, h = 40},
  {x = 1000, y = 150, w = 125, h = 40},

  -- {x = 400, y = 150, w = 300, h = 40},

}

local levels_walls = {
   {
  {x = 0, y = 0, w = WIDTH, h = 40},
  {x = 0, y = HEIGHT - 40, w = WIDTH, h = 40},
  {x = 0, y = 0, w = 40, h = HEIGHT},
  {x = WIDTH - 40, y = 0, w = 40, h = HEIGHT},

  {x = 200, y = 200, w = 40, h = 350},
  {x = 400, y = 320, w = 40, h = 400},
  {x = 600, y = 320, w = 40, h = 220},
  {x = 810, y = 180, w = 40, h = 220},
  {x = 1030, y = 300, w = 40, h = 220},

  {x = 400, y = 150, w = 450, h = 40},
  {x = 600, y = 520, w = 450, h = 40},
  {x = 1000, y = 150, w = 125, h = 40},
  },

 {
  {x = 0, y = 0, w = WIDTH, h = 40},
  {x = 0, y = HEIGHT - 40, w = WIDTH, h = 40},
  {x = 0, y = 0, w = 40, h = HEIGHT},
  {x = WIDTH - 40, y = 0, w = 40, h = HEIGHT},

  {x = 200, y = 180, w = 40, h = 550},
  {x = 600, y = 320, w = 40, h = 400},

  {x = 400, y = 300, w = 40, h = 160},
  {x = 400, y = 520, w = 40, h = 180},
  {x = 600, y = 340, w = 40, h = 220},
  {x = 810, y = 180, w = 40, h = 220},
  {x = 1030, y = 300, w = 40, h = 220},

  {x = 200, y = 150, w = 450, h = 40},
  {x = 600, y = 520, w = 450, h = 40},
  {x = 1000, y = 150, w = 125, h = 40},
  }
}


local touch_buttons = {
  {name = "up", x = 130, y = 450, w = 80, h = 80, pressed = 0},
  {name = "down", x = 130, y = 580, w = 80, h = 80, pressed = 0},
  {name = "left", x = 40, y = 515, w = 80, h = 80, pressed = 0},
  {name = "right", x = 220, y = 515, w = 80, h = 80, pressed = 0},

  {name = "sprint", x = 1000, y = 515, w = 200, h = 80, pressed = 0},

  {name = "smoke_bomb", x = 1100, y = 100, w = 80, h = 80, pressed = 0},

}
local coin
local slimes = {}
local diamond


local levels_count = 18
local max_level = 1
local current_level = 2

local levels_buttons = {}


local state = "levels"
local score = 0
local best = 0
local time = 0
local hurt_time = 0
local hearts = 0

local diamond_collected = 0
local flash_on = 0
local stick_on = 0

local equipped_smoke_bombs = 0
local trapped = 0
local hidden = 0

local infos = {}
local guards = {}
local sticks = {}
local flashes = {}
local traps = {}
local smoke_bombs = {}
local active_bombs = {}


local def_sprint_time = 3
local def_recover_time = 1.5
local sprint_time = def_sprint_time
local recover_time = 0
local sprinting = 0
local def_flash_time = 5
local flash_time = 0


local images = {}
local sounds = {}
local fonts = {}

local font, bigfont


local darkness_checkbox = {x = 690, y = 400, h = 30, w = 30, color = {1, 1, 1}, active = 0}
local morehealth_checkbox = {x = 690, y = 450, h = 30, w = 30, color = {1, 1, 1}, active = 0}



local function draw_sprite(image, box)
  local scalex = box.w / image:getWidth()
  local scaley = box.h / image:getHeight()
  love.graphics.draw(image, box.x, box.y, 0, scalex, scaley)
end

local function draw_animated(sprite, box)
  local frame = math.floor(time * sprite.fps) % sprite.frames + 1
  local scaleX = box.w / sprite.width
  local scaley = box.h / sprite.height
  love.graphics.draw(sprite.image, sprite.quads[frame], box.x, box.y, 0, scalex, scaley)
end

local function draw_info(text)
  local info = {text = text, y= 120, time = 5}
  table.insert(infos, info)
end

local function play(sound)
  sound:stop()
  sound:play()
end

local function freespot(w, h)
 while true do
    local box = {
      x = love.math.random(0, WIDTH - w),
      y = love.math.random(0, HEIGHT - h),
      w = w,
      h = h,
    }
    local free = true
    for _, wall in ipairs(walls) do
      if cupid.overlaps(box, wall) then
        free = false
      end
    end
    if free then
      return box
    end
  end
end

local function place_coin()
  repeat
    coin = freespot(32 , 32)
  until not cupid.overlaps(coin, player)
end

local function place_flash()
  repeat
    flash = freespot(32 , 32)
    table.insert(flashes, flash)
  until not cupid.overlaps(flash, player)
end

local function place_stick()
  repeat
    stick = freespot(32 , 32)
    table.insert(sticks, stick)
  until not cupid.overlaps(stick, player)
end

local function place_smoke_bomb()
  repeat
    smoke_bomb = freespot(32 , 32)
    table.insert(smoke_bombs, smoke_bomb)
  until not cupid.overlaps(smoke_bomb, player)
end

local function place_trap()
  repeat
    trap = freespot(32 , 32)
    table.insert(traps, trap)
  until not cupid.overlaps(trap, player)
end





local function add_slime()
  local slime
  repeat
    slime = freespot(32, 32)
  until math.abs(slime.x - player.x) + math.abs(slime.y - player.y) > 250

    slime.vx, slime.vy = 0, 50
  -- if love.math.random(2) == 1 then slime.vx = -120 end
  -- if love.math.random(2) == 1 then slime.vy = -120 end

  -- table.inset()

  table.insert(slimes, slime)
end



local function start_game()
  state = "play"

  if morehealth_checkbox.active == 1 then
    hearts = 5
  else
    hearts = 3
  end


  walls = levels_walls[current_level]

  -- draw_infurt_time tartedbestscore = 0
  best = 0
  time = 0
  hurt_time = 0
  diamond_collected = 0
  flash_on = 0
  stick_on = 0
  equipped_smoke_bombs = 0
  trapped = 0
  hidden = 0

  infos = {}
  guards = {}
  sticks = {}
  flashes = {}
  traps = {}
  smoke_bombs = {}
  active_bombs = {}



  diamond = {x = 1100, y = 600, h =32, w = 32}

  player.x, player.y = 120, 600
  -- print(slime.p1[1])


  if darkness_checkbox.active == 1 then
    place_flash()
  end

  place_stick()
  place_trap()
  place_smoke_bomb()



  local guard = {x = 100, y = 100, vx = 50, vy = 0, mode = "x", p1 = 100, p2 = 600, p0 = 100}
  table.insert(guards, guard)

  guard = {x = 220, y = 250, mode = "x", p1 = 220, p2 = 700, p0 = 250}
  table.insert(guards, guard)

  guard = {x = 500, y = 100, mode = "x", p1 = 500, p2 = 900, p0 = 100}
  table.insert(guards, guard)

  guard = {x = 900, y = 250, mode = "x", p1 = 900, p2 = 1100, p0 = 250}
  table.insert(guards, guard)

  guard = {x = 900, y = 600, mode = "x", p1 = 900, p2 = 1100, p0 = 600}
  table.insert(guards, guard)

  guard = {x = 300, y = 150, mode = "y", p1 = 100, p2 = 600, p0 = 300}
  table.insert(guards, guard)

  guard = {x = 1120, y = 200, mode = "y", p1 = 200, p2 = 600, p0 = 1140}
  table.insert(guards, guard)

  for i = 1, #guards do
    guards[i].w = 32
    guards[i].h = 32
    guards[i].vx = 50
    guards[i].vy = 50
    guards[i].sleep = 0
    guards[i].min = 0
    guards[i].force_see = 0


  end


  -- local slimxe = {150, 150 32, 32}

  -- add_slime()
end


local function win()
  if state == "play" then
    state = "win"
    if current_level == max_level then
      max_level = max_level + 1
    end
    current_level = current_level + 1
  end
end



local function update_player(dt)

  if trapped == 0 then
    local dx = cupid.input.axis("left", "right")
    local dy = cupid.input.axis("up", "down")


      if touch_buttons[1].pressed == 1 then dy = -1 end
    if touch_buttons[2].pressed == 1 then dy = 1 end
    if touch_buttons[3].pressed == 1 then dx = -1 end
    if touch_buttons[4].pressed == 1 then dx = 1 end
print(dx, dy)


    if touch_buttons[5].pressed == 1 and sprint_time > 0 then
    player.speed = player.speed2
    sprinting = 1
    end
  if touch_buttons[5].pressed == 0 then
    if recover_time >= def_recover_time then recover_time = 0 end
    player.speed = player.speed1
    sprinting = 0
    end


    dx = dx * player.speed * dt
    dy = dy * player.speed * dt

    cupid.move(player, dx, dy, walls)
    player.dx = dx
    player.dy = dy
  else
    trapped = trapped - dt
    trapped = math.max(trapped, 0)
  end

  if cupid.overlaps(player, coin) then
    score = score + 1
    play(sounds.coin)
    place_coin()
  end

  if cupid.overlaps(player, diamond) then
    diamond_collected = 1
    diamond = {x = 3100, y = 600, h =32, w = 32}
    draw_info("Now find the exit.")
  end

  for i = #flashes, 1, -1 do
    if cupid.overlaps(player, flashes[i]) then
      table.remove(flashes, i)
      play(sounds.collect)
      draw_info("You got temporary increased light range.")
      flash_on = 1
      flash_time = 0
      place_flash()
    end
  end

  for i = #sticks, 1, -1 do
    if cupid.overlaps(player, sticks[i]) then
      table.remove(sticks, i)
      play(sounds.collect)
      draw_info("Use this stick to paralyze guards.")
      stick_on = 1
      place_stick()
    end
  end

  for i = #smoke_bombs, 1, -1 do
    if cupid.overlaps(player, smoke_bombs[i]) then
      table.remove(smoke_bombs, i)
      play(sounds.collect)
      equipped_smoke_bombs = equipped_smoke_bombs + 1
      draw_info("Use this smoke bomb to flee from guards.")
      place_smoke_bomb()
    end
  end

  for i = #traps, 1, -1 do
    if cupid.overlaps(player, traps[i]) then
      table.remove(traps, i)
      play(sounds.trap)
      draw_info("Ouch .. you're trapped.")
      trapped = 3
      place_trap()

      for j = 1, #guards do
        if guards[j].dist <= 250 then
          guards[j].force_see = 1
          -- print("trig")
        end
      end
    end
  end

end

local function update_guards(dt)
  for _, guard in ipairs(guards) do
    local hit = cupid.move(guard, guard.vx * dt, guard.vy * dt, walls)

    if hit.left or hit.right then
      guard.vx = -guard.vx
    end

    if hit.up or hit.down then
      guard.vy = -guard.vy
    end

    -- guard.vy =  50

  -- local guard = {x = 150, y = 150, w = 32, h = 32, vx = 10, vy = 10, p1 = {500, 80}, p2 = {100, 80}}

    -- print(guard.x)
    -- print(guard.x, guard.p1[1], guard.p2[1])

    -- if guard.mode == "x" then print("x") end

    if guard.mode == "x" then
      if guard.x > math.max(guard.p1, guard.p2) then
        -- print(1)
        guard.vx = -50
      elseif guard.x < math.min(guard.p1, guard.p2) then
        guard.vx = 50
      end

      local dist = guard.y - guard.p0

      if dist >= 3 then
        guard.vy = -50
      elseif dist <= -3 then
        guard.vy = 50
      else guard.vy = 0
      end

    elseif guard.mode == "y" then
      if guard.y > math.max(guard.p1, guard.p2) then
        guard.vy = -50
      elseif guard.y < math.min(guard.p1, guard.p2) then
        guard.vy = 50
      end
      local dist = guard.x - guard.p0
      if dist >= 3 then
        guard.vx = -50
      elseif dist <= -3 then
        guard.vx = 50
      else guard.vx = 0
      end
    end



    -- print(dist)
    -- print()

    -- if guard.y > guard.p1[1] then
    --   -- print(1)
    --   guard.vy = -50
    -- elseif guard.y < guard.p2[1] then
    --   guard.vy = 50
    -- end


      -- print(2)
    -- print(guard.vx)
    -- elseif guard.x > guard.p2[1] then
    --   guard.vx = 200
    -- elseif guard.x < guard.p2[1] then
    --   guard.vx = -200
    -- else guard.vx = 0 end


    -- if guard.y < guard.p1[2] and guard.vy == -200 then
    --   guard.vy = 200
    -- elseif guard.y > guard.p1[2] and guard.vy == 200 then
    --   guard.vy = -200
    -- -- else guard.vy = 0 end
    -- end




    -- print(guard.y)



    -- print(guard.x )
    -- print(guard.p1[1])

    if guard.see == 1 and hidden == 0 then
      guard.vx, guard.vy = 300, 300

      if guard.x > player.x then
        if guard.vx > 0 then guard.vx = -guard.vx end
      else
        if guard.vx < 0 then guard.vx = -guard.vx end
      end
      if guard.y > player.y then
        if guard.vy > 0 then guard.vy = -guard.vy end
      else
        if guard.vy < 0 then guard.vy = -guard.vy end
      end
    elseif guard.force_see == 1 and hidden == 0 then
        guard.vx, guard.vy = 100, 100

      if guard.x > player.x then
        if guard.vx > 0 then guard.vx = -guard.vx end
      else
        if guard.vx < 0 then guard.vx = -guard.vx end
      end
      if guard.y > player.y then
        if guard.vy > 0 then guard.vy = -guard.vy end
      else
        if guard.vy < 0 then guard.vy = -guard.vy end
      end
    else
      if guard.vx == 300 or guard.vx == 100 then
      guard.vx, guard.vy = 75, -75
      elseif guard.vx == -300 or guard.vx == -100 then
      guard.vx, guard.vy = -75, 75
      end
    end


    if guard.sleep > 0 then
      guard.vx = 0
      guard.vy = 0
      guard.see = 0
      guard.force_see = 0
      guard.sleep = guard.sleep - dt
      -- print("xx")
      if guard.sleep < 0 then
        guard.sleep = 0
        guard.vx = 50
        guard.vy = 50
      end

    end


    if hurt_time <= 0 and cupid.overlaps(player, guard) and guard.sleep == 0 and hidden == 0 then
      hearts = hearts -1
      hurt_time = 1.5
      play(sounds.hurt)

      trapped = 0

      if hearts == 0 then
        state = "over"
        if score > best then
          best = score
          cupid.save("best", best)
        end
      end
    end
  end
end



function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest") -- defatult settings
  font = love.graphics.newFont(20)
  bigfont = love.graphics.newFont(48)

  images.player = love.graphics.newImage("sprites/player.png")
  images.coin = cupid.sprite("sprites/coin.png")
  images.heart = love.graphics.newImage("sprites/heart2.png")
  images.coin2 = love.graphics.newImage("sprites/coin2.png")

  images.slime = love.graphics.newImage("sprites/guard.png")
  images.diamond = love.graphics.newImage("sprites/diamond.png")
  images.flash = love.graphics.newImage("sprites/flash.png")
  images.stick = love.graphics.newImage("sprites/stick.png")
  images.trap = love.graphics.newImage("sprites/trap.png")

  images.smoke_bomb = love.graphics.newImage("sprites/smoke_bomb.png")



  fonts.baloo18 = love.graphics.newFont("baloo.ttf", 18)
  fonts.baloo22 = love.graphics.newFont("baloo.ttf", 22)
  fonts.baloo40 = love.graphics.newFont("baloo.ttf", 40)
  fonts.baloo48 = love.graphics.newFont("baloo.ttf", 48)



  sounds.coin = love.audio.newSource("sfx/coin.wav", "static")
  sounds.hurt = love.audio.newSource("sfx/hurt.wav", "static")
  -- sounds.flash = love.audio.newSource("sfx/flash_collect.wav", "static")
  sounds.hit = love.audio.newSource("sfx/hurt.wav", "static")
  sounds.trap = love.audio.newSource("sfx/trap.wav", "static")

  sounds.collect = love.audio.newSource("sfx/collect.wav", "static")



  best = cupid.load("best", 0)

  diamond = {x = 1100, y = 600, h =32, w = 32}


  cupid.input.bind("start", {"space", "return", "pad:a"})

  place_coin()

  if state == "levels" then
local tempx = 250
    local tempy = 250

for i = 1, levels_count+15 do
      level = {n=i, x= tempx, y =tempy, }

      table.insert(levels_buttons, level)

      tempx = tempx + 64+16
      if i % 10 == 0 then
tempy = tempy + 64+16
        tempx = 250
      end
      -- tempy = tempy + 25

    end




  end

  -- add_slime()
  -- add_slime()
  -- add_slime()
  -- add_slime()


end

local function draw_centered(text, y, font)
  love.graphics.setFont(font)
  love.graphics.printf(text, 0, y, WIDTH, "center")
end

local function draw_font(text, x, y, font)
  love.graphics.setFont(font)
  love.graphics.printf(text, x, y, WIDTH)
end




function love.update(dt)
  cupid.update(dt)
  time  = time + dt
  hurt_time = hurt_time - dt
  recover_time = recover_time + dt
  -- print(recover_time)

  if flash_on then
    flash_time = flash_time + dt
    if flash_time >= def_flash_time then
      flash_on = 0
      flash_time = 0
    end
  end

  for i = #active_bombs, 1, -1 do
    active_bombs[i].time = active_bombs[i].time - dt
    if active_bombs[i].time <= 0 then
      table.remove(active_bombs, i)
    end
  end

  if sprinting == 0 and sprint_time < 5 then
    sprint_time = sprint_time + dt*2
    sprint_time = math.min(sprint_time, def_sprint_time)
  end


  -- if recover_time >= def_recover_time and sprinting == 0 then
  --   sprint_time = def_sprint_time
  -- end

  if sprinting == 1 then
    sprint_time = sprint_time - dt
    -- print("uh")
    -- print(sprint_time)
    if sprint_time <= 0 then
      player.speed = player.speed1
      recover_time = 0
      sprinting = 0
    end
  else
  end


  if player.x > 570 and player.x < 670 and player.y < 50 then
    if diamond_collected == 1 then
      win()
    else
      draw_info("Get the diamond first.")
    end
    -- print(player.x) -- 570:670
    -- print(player.y) -- 40
    -- if math.abs(player.x - 600)
  end

  for i = #infos, 1, -1 do
    info = infos[i]
    if info.time <= 1 then
      info.y = info.y - dt*30
    end
    info.time = info.time - dt
    if info.time <= 0 then
      table.remove(infos, i)
    end
  end



  for i = 1, #touch_buttons do
    local x, y = 0,0
    button = touch_buttons[i]
    button.pressed = 0
    for j, id in ipairs(love.touch.getTouches()) do
   x, y = love.touch.getPosition(id)



  if x >= button.x and x <= button.x+button.w and y >= button.y and y <= button.y+button.h then
    button.pressed = 1

        end
      end
  end

  if equipped_smoke_bombs > 0 and touch_buttons[6].pressed == 1  then
    print("smoke")
    equipped_smoke_bombs = equipped_smoke_bombs - 1
    local bomb = {x = player.x + 16, y = player.y+16, time = 5}
    table.insert(active_bombs, bomb)
  end

  if state == "play" then
    update_player(dt)
    update_guards(dt)

    -- update_slimes(dt)
  elseif cupid.input.pressed("start") then
    start_game()
  end
end

-- local flash_on = 1

local function light_circle()
  if flash_on == 0 then
   love.graphics.circle("fill", player.x+16, player.y+16, 100, 100)
  else
   love.graphics.circle("fill", player.x+16, player.y+16, 260, 260)
  end
end


local function draw_button(box)
  -- print(box.color[1])
  -- print(box.color[2])
  -- print(box.color[3])
  love.graphics.setColor(box.color[1], box.color[2], box.color[3])
  love.graphics.rectangle("fill", box.x, box.y, box.w, box.h)
end

local function draw_checkbox(box, x, y, r)
  love.graphics.setColor(box.color[1], box.color[2], box.color[3])
  love.graphics.circle("fill", x, y+r, r)
  love.graphics.setColor(1,1,1)
  love.graphics.setLineWidth(3)
  love.graphics.circle("line", x, y+r, r)
  love.graphics.setLineWidth(1)


end



local function add_flash()
  local flash = freespot(32, 32)

end

function love.draw()
  love.graphics.clear(0.48, 0.43, 0.48)

  love.graphics.setColor(0.25, 0.2, 0.35)

  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end


  love.graphics.setColor (0.20, 0.15, 0.19)
  love.graphics.rectangle("fill", 600, 30, 80, 10)

  love.graphics.setColor(1, 1, 1)

  draw_centered("EXIT",  25, fonts.baloo18)


  if diamond_collected == 0 then draw_sprite(images.diamond, diamond) end
  draw_animated(images.coin, coin)


  for _, item in ipairs(flashes) do
    draw_sprite(images.flash, item)
  end

  for _, item in ipairs(sticks) do
    draw_sprite(images.stick, item)
  end

  for _, item in ipairs(traps) do
    draw_sprite(images.trap, item)
  end

  for _, item in ipairs(smoke_bombs) do
    draw_sprite(images.smoke_bomb, item)
  end


  love.graphics.setColor(1,1,1)

  local min_dist = 999
  local guard_n = nil

  for i = 1, #guards do
    -- print(guard.dist)
    guards[i].min = 0
    if guards[i].dist == nil then break end
    if min_dist > guards[i].dist and guards[i].sleep == 0 then
      min_dist = guards[i].dist
      guard_n = i
      -- print(guards[i])
    end
  end

  if guard_n ~= nil and min_dist <= 80 and stick_on then
    guards[guard_n].min = 1
  end

  for _, guard in ipairs(guards) do
    -- if guard.dist
    draw_sprite(images.slime, guard)

    if guard.min == 1 then
      love.graphics.setBlendMode("add")
      draw_sprite(images.slime, guard)

      -- love.graphics.setColor(1, 1, 1, 0.3)
      -- love.graphics.rectangle("fill", guarwd.x, guard.y, guard.w, guard.h)
    end

    love.graphics.setBlendMode("alpha")
    love.graphics.setColor(1, 1, 1)

    -- print(slime)
    -- print(slime.x)
    -- print(slime.h)
    -- print(slime.w)
    -- print(math.abs(slime.x - player.x) + math.abs(slime.y - player.y))

    local dx = guard.x + guard.w/2 - player.x - player.w/2
    local dy = guard.y + guard.h/2 - player.y - player.h/2
    -- print(math.sqrt(math.pow(dx, 2) + math.pow(dy, 2)))
    local dist = math.sqrt(math.pow(dx, 2) + math.pow(dy, 2))

    guard.dist = dist

    local facing = math.atan2(guard.vy, guard.vx)
    local to_player = math.atan2(-dy, -dx)
    -- print(to_player)
    -- print(facing)
    local diff = to_player - facing
    -- print(diff)
    if diff > math.pi then diff = diff - 2*math.pi end
    if diff < -math.pi then diff = diff + 2*math.pi end

    love.graphics.setColor(1,1,1, 0.4)
    if math.abs(diff) <= math.rad(45) and dist <= 100 then
        love.graphics.setColor(.5,.2,0, 0.4)
        guard.see = 1
    elseif dist <= 250 then
      love.graphics.setColor(1,1,1, 0.4)
      guard.see = 0
    else
      guard.force_see = 0
    end
    -- love.graphics.arc("fill", guard.x + guard.w/2, guard.y + guard.h/2, 50, 1, 5)
    if guard.sleep == 0 then
      love.graphics.arc("fill", guard.x + guard.w/2, guard.y + guard.h/2, 100, facing - math.rad(45), facing + math.rad(45))
    end
    love.graphics.setColor(1,1,1)

    -- love.graphics.circle("line", slime.x + slime.w/2, slime.y + slime.h/2, 100, 100)
  end

  love.graphics.setColor(1,1,1)
  if hurt_time <= 0 or math.floor(hurt_time * 10) % 2 == 0 then
    draw_sprite(images.player, player)
  end


  -- love.graphics.stencil(myStencilFunction, "replace", 1)

  -- love.graphics.setStencilTest("greater", 0)

  -- love.graphics.setColor(0, 0, 0, 0.95)
  -- love.graphics.rectangle("fill", 40, 40, 1240, 680)
  -- love.graphics.setStencilTest()

  love.graphics.stencil(light_circle, "replace", 2)
  love.graphics.setStencilTest("equal", 0)
  love.graphics.setColor(0, 0, 0, 1)

  if state ~= "play" or darkness_checkbox.active == 1 then
    love.graphics.rectangle("fill", 0, 0, 1280, 720)
  end

  love.graphics.setStencilTest()

  love.graphics.setColor(1, 1, 1)
  draw_sprite(images.coin2, {x=48, y=6, h=32, w=32})
  love.graphics.setFont(love.graphics.newFont("baloo.ttf", 32))
  love.graphics.print("x" .. score, 85, 0, math.rad(0))

  love.graphics.setColor(1, 1, 1)
  draw_sprite(images.smoke_bomb, {x=160, y=6, h=32, w=32})
  love.graphics.setFont(love.graphics.newFont("baloo.ttf", 32))
  love.graphics.print("x" .. equipped_smoke_bombs, 190, 0, math.rad(0))


  for i = 1, hearts do
    draw_sprite(images.heart, { x = WIDTH - 8 - 36 * i, y = 4, w = 32, h = 32 })
  end

  love.graphics.setColor(0.55, 0.5, 0.7)
  love.graphics.rectangle("fill", 290, 7, 100, 25)
  love.graphics.setColor(0.580, 0.000, 0.827)

  -- print(sprint_time)
  love.graphics.rectangle("fill", 290, 7, 100/3*sprint_time, 25)

  if stick_on == 1 then
    local stick = {x = player.x+16, y = player.y, h = 32, w = 32}
    draw_sprite(images.stick, stick)
  end

  local smoke_bombs_hidden = 0

  for i = 1, #active_bombs do
    local item = active_bombs[i]
    love.graphics.setColor(0.788, 0.816, 0.824, item.time/5*0.9)
    local r = 100
    love.graphics.circle("fill", item.x, item.y, r)

    if item.x+r >= player.x and item.x-r <= player.x and item.y+r >= player.y and item.y-r <= player.y then
      smoke_bombs_hidden = smoke_bombs_hidden + 1
    end
  end

  if smoke_bombs_hidden > 0 then
    hidden = 1
  else
    hidden = 0
  end
    -- print(player.x, item.x)


    if state ~= "play" and state ~= "levels" then
    love.graphics.setColor(0.28, 0.04, 0.05)
    love.graphics.rectangle("fill", 230, 160, WIDTH - 460, 350)
    love.graphics.setColor(0.42, 0.42, 0.45)
    love.graphics.setLineWidth(6)
    love.graphics.rectangle("line", 230, 160, WIDTH - 460, 350)
    love.graphics.setLineWidth(1)
    love.graphics.setColor(0.62, 0.6, 0.63)

  end

    if state == "levels" then
    love.graphics.clear(0, 0, 0)
local tempx = 250
    local tempy = 250

for i = 1, levels_count do

      if i <= max_level then
    love.graphics.setColor(1,1,1)
      else
        love.graphics.setColor(0.1, 0.1, 0.1)
      end


    love.graphics.rectangle("fill", tempx, tempy ,  64, 64)

    love.graphics.setColor(0.5, 0.5, 1)
    draw_font(i, tempx+25-math.min(i, 13), tempy, fonts.baloo40)


      tempx = tempx + 64+16
      if i % 10 == 0 then
tempy = tempy + 64+16
        tempx = 250
      end
      -- tempy = tempy + 25

    end




    end



    if state == "title" then
    draw_centered("Heist Game",  190, fonts.baloo48)
    draw_centered("You have to steal the diamond and escape through the exit.", 270, fonts.baloo22)
    draw_centered("Arrow keys or WASD to move, shift to sprint. Press Space to start.", 300, fonts.baloo22)
    draw_centered("Best: " .. best, 350, fonts.baloo22)
    -- draw_centered("Full darkness?", 400, fonts.baloo22)
    draw_font("Full darkness?", 540, 400, fonts.baloo22)
    draw_font("More Health?", 540, 450, fonts.baloo22)
    draw_checkbox(darkness_checkbox, 700, 408, 10)
    draw_checkbox(morehealth_checkbox, 700, 458, 10)

    -- draw_checkbox(morehealth_checkbox)

  elseif state == "over" then
    draw_centered("You lose!", 190, fonts.baloo48)
    draw_centered("Coins: " .. score, 270, fonts.baloo22)
    draw_centered("Space to restart.", 300, fonts.baloo22)
    draw_centered("Best: " .. best, 350, fonts.baloo22)
    draw_font("Full darkness?", 540, 400, fonts.baloo22)
    draw_font("More Health?", 540, 450, fonts.baloo22)
    draw_checkbox(darkness_checkbox, 700, 408, 10)
    draw_checkbox(morehealth_checkbox, 700, 458, 10)
  elseif state == "win" then
    draw_centered("Level " .. current_level, 190, fonts.baloo48)
    draw_centered("Coins: " .. score, 270, fonts.baloo22)
    -- draw_centered("Best: " .. best, 350, fonts.baloo22)
    draw_font("Full darkness?", 540, 400, fonts.baloo22)
    draw_font("More Health?", 540, 450, fonts.baloo18)
    draw_checkbox(darkness_checkbox, 700, 408, 10)
    draw_checkbox(morehealth_checkbox, 700, 458, 10)

    end

for i = #infos, 1, -1 do
    info = infos[i]
    love.graphics.setColor(1, 1, 1, info.time/1)

    love.graphics.printf(info.text, 0, info.y, WIDTH, "center")
  end

love.graphics.setColor(1,1,1)
  for _, button in ipairs(touch_buttons) do
    love.graphics.rectangle("fill", button.x, button.y, button.w, button.h)
  end

end

function love.touchpressed(id, x, y, dx, dy, pressure)
  --print(x)

  for i = 1, #touch_buttons do
    button = touch_buttons[i]

    if x >= button.x and x <= button.x+button.w and y >= button.y and y <= button.y+button.h then
      print(button.name)

      --button.pressed = 1

      --button.pressed = 0
    end
  end
end


function love.mousepressed(x, y, button, istouch, presses)
  -- print(x, y)
  --print(x)
  if state ~= "play" and x > darkness_checkbox.x and x < darkness_checkbox.x + darkness_checkbox.w and  y > darkness_checkbox.y and y < darkness_checkbox.y + darkness_checkbox.h  then
    -- print("asd")
    if darkness_checkbox.active == 0 then
      darkness_checkbox.active = 1
      darkness_checkbandcolor = {0.18, 0.8, 0.44}
    else
      darkness_checkbox.active = 0
      darkness_checkbox.color = {1, 1, 1}
    end
  end
  if state ~= "play" and x > morehealth_checkbox.x and x < morehealth_checkbox.x + morehealth_checkbox.w and  y > morehealth_checkbox.y and y < morehealth_checkbox.y + morehealth_checkbox.h  then
    print("asd")
    if morehealth_checkbox.active == 0 then
      morehealth_checkbox.active = 1
      morehealth_checkbox.color = {0.18, 0.8, 0.44}
    else
      morehealth_checkbox.active = 0
      morehealth_checkbox.color = {1, 1, 1} end


  elseif state == "levels" then
--print("y")
    --print(#levels_buttons)
    for i = 1, #levels_buttons do
      button = levels_buttons[i]
-- print(x, button.x, button.x+64, y, button.y)
      --print(x >= button.x)
      --print(x <= button.x+64)
      --print(y >= button.y)
      --print(y <= button.y+64)
      if x >= button.x and x <= button.x+64 and y >= button.y and y <= button.y+64 then

        if i <= max_level then
          current_level = i
          draw_info("Level " .. i)
state = "title"

        print(i)
          else
           draw_info("Not unlocked level")
          end
      end




    end

  elseif state ~= "play" then
    start_game()

  --elseif state == "play" then
 --   love.graphics.rectangle()
  --end

    if state == "play" and stick_on == 1 then
    play(sounds.hit)

    local min_dist = 999
    local guard = nil

    for i = 1, #guards do
      -- print(guard.dist)
      if min_dist > guards[i].dist and guards[i].sleep == 0 then
        min_dist = guards[i].dist
        guard = i
        -- print(guards[i])
      end
    end

    if guard == nil then return end
    if min_dist > 80 then return end

    -- print("snj")
    guards[guard].sleep = 5

    stick_on = 0
    -- print(guard_n)
    -- print(min_dist)
  end

end

function love.keypressed(key, scancode, isrepeat)
  if key == "escape" then
    love.event.quit()
  end
  -- print(key)
  if key == "lshift" and sprint_time > 0 then
    player.speed = player.speed2
    sprinting = 1
  end

  if equipped_smoke_bombs > 0 and key == "p" then
    print("smoke")
    equipped_smoke_bombs = equipped_smoke_bombs - 1
    local bomb = {x = player.x + 16, y = player.y+16, time = 5}
    table.insert(active_bombs, bomb)
  end
  end
  -- print(isrepeat)
  -- print(scancode)
end

function love.keyreleased(key, scancode)
  if key == "lshift" then
    if recover_time >= def_recover_time then recover_time = 0 end
    player.speed = player.speed1
    sprinting = 0
  end
end
