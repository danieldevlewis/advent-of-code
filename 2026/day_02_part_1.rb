# frozen_string_literal: true

program = ARGF.read.strip.chars

CYCLE = "roygbv"
COLOURS = CYCLE.chars.map.with_index.to_h

program.reduce(0) do |pos, colour|
  cycle_pos = pos % CYCLE.length
  next_pos = COLOURS[colour]
  pos += CYCLE.length if next_pos <= cycle_pos
  pos + next_pos - cycle_pos
end.then { p it }
