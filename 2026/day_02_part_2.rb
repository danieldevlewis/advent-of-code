# frozen_string_literal: true

program = ARGF.read.strip

CYCLE = "roygbv"
COLOURS = CYCLE.chars.map.with_index.to_h

def distance(sequence)
  sequence.chars.reduce(0) do |pos, colour|
    cycle_pos = pos % CYCLE.length
    next_pos = COLOURS[colour]
    pos += CYCLE.length if next_pos <= cycle_pos
    pos + next_pos - cycle_pos
  end
end

counts = program.chars.tally
# Probably a cleaner way to do this, but there aren't that many combinations to check
counts.keys.permutation.map do |order|
  test_program = order.map { it * (counts[it] || 0) }.join
  distance(test_program)
end.max.then { p it }
