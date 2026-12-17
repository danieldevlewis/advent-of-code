# frozen_string_literal: true

require "debug"
require "matrix"

V = Vector

grid = ARGF.each_line.map(&:chomp).flat_map.with_index do |line, y|
  line.chars.map.with_index do |char, x|
    next if char == "#"

    [V[x, y], char.tr('|\-F7LJ', "│─┌┐└┘")]
  end
end.compact.to_h

def draw(grid, pos = Set.new)
  xrange = Range.new(*grid.keys.map { it[0] }.minmax)
  yrange = Range.new(*grid.keys.map { it[1] }.minmax)

  yrange.map do |y|
    xrange.map do |x|
      print "\e[31m" if pos.include?(V[x, y])
      print grid[V[x, y]] || "█"
      print "\e[0m" if pos.include?(V[x, y])
    end
    print "\n"
  end
end

# Add traces we can be certain about (part 1)

MAP_STATES = {
  "┌" => [
    { V[1, 0] => ["┘", "┐", "─"], V[0, 1] => ["└", "┘", "│"] },
    { V[-1, 0] => [nil, "┐", "┘", "│"], V[0, -1] => [nil, "└", "┘", "─"] }
  ],
  "┐" => [
    { V[-1, 0] => ["┌", "└", "─"], V[0, 1] => ["└", "┘", "│"] },
    { V[0, -1] => [nil, "└", "┘", "─"], V[1, 0] => [nil, "┌", "└", "│"] }
  ],
  "┘" => [
    { V[-1, 0] => ["┌", "└", "─"], V[0, -1] => ["┌", "┐", "│"] },
    { V[0, 1] => [nil, "┌", "┐", "─"], V[1, 0] => [nil, "┌", "└", "│"] }
  ],
  "└" => [
    { V[1, 0] => ["┘", "┐", "─"], V[0, -1] => ["┌", "┐", "│"] },
    { V[0, 1] => [nil, "┌", "┐", "─"], V[-1, 0] => [nil, "┐", "┘", "│"] }
  ],
  "─" => [
    { V[-1, 0] => ["┌", "└", "─"], V[1, 0] => ["┐", "┘", "─"] },
    { V[0, 1] => [nil, "┌", "┐", "─"], V[0, -1] => [nil, "└", "┘", "─"] }
  ],
  "│" => [
    { V[0, -1] => ["┌", "┐", "│"], V[0, 1] => ["└", "┘", "│"] },
    { V[-1, 0] => [nil, "┘", "┐", "│"], V[1, 0] => [nil, "┌", "└", "│"] }
  ]
}

size = 0
loop do
  damaged = grid.select { |_, v| v == "." }.map { it[0] }
  break if size == damaged.size

  size = damaged.size
  damaged.each do |pos|
    grid[pos] = (MAP_STATES.find do |_, rule_sets|
      rule_sets.any? do |rules|
        rules.all? do |d, is|
          is.include?(grid[pos + d])
        end
      end
    end&.first || ".")
  end
end

# Find continuous groups of broken traces

groups = grid.select { |_, v| v == "." }.keys.map { Set[it] }
grouped = []
NEIGHBOURS = [V[0, -1], V[1, 0], V[0, 1], V[-1, 0]]
neighbour_cache = Hash.new { |h, k| h[k] = NEIGHBOURS.map { k + it } }

loop do
  break if groups.empty?

  first, *compare = groups
  size = first.size
  compare.delete_if do
    first.merge(it) if first.intersect?(it.flat_map { neighbour_cache[it] })
  end

  if size == first.size
    grouped << first
    groups = compare
  end
end

# Find all valid trace solutions for each group of broken traces#

POTENTIAL_TRACES = {
  V[-1, 0] => {
    "─" => %w[┐ ┘ ─],
    "┌" => %w[┐ ┘ ─],
    "└" => %w[┐ ┘ ─],
    "│" => %w[┌ └ │],
    "┐" => %w[┌ └ │],
    "┘" => %w[┌ └ │],
    nil => %w[┌ └ │],
    "." => %w[┌ └ │ ┐ ┘ ─]
  },
  V[1, 0] => {
    "─" => %w[┌ └ ─],
    "┐" => %w[┌ └ ─],
    "┘" => %w[┌ └ ─],
    "│" => %w[┐ ┘ │],
    "┌" => %w[┐ ┘ │],
    "└" => %w[┐ ┘ │],
    nil => %w[┐ ┘ │],
    "." => %w[┌ └ │ ┐ ┘ ─]
  },
  V[0, -1] => {
    "─" => %w[┌ ┐ ─],
    "└" => %w[┌ ┐ ─],
    "┘" => %w[┌ ┐ ─],
    "│" => %w[└ ┘ │],
    "┌" => %w[└ ┘ │],
    "┐" => %w[└ ┘ │],
    nil => %w[┌ ┐ ─],
    "." => %w[┌ └ │ ┐ ┘ ─]
  },
  V[0, 1] => {
    "─" => %w[└ ┘ ─],
    "┌" => %w[└ ┘ ─],
    "┐" => %w[└ ┘ ─],
    "│" => %w[┌ ┐ │],
    "└" => %w[┌ ┐ │],
    "┘" => %w[┌ ┐ │],
    nil => %w[└ ┘ ─],
    "." => %w[┌ └ │ ┐ ┘ ─]
  }
}

def potential_traces(grid, pos)
  NEIGHBOURS.map { POTENTIAL_TRACES[it][grid[pos + it]] || [] }.reduce(:&)
end

grouped.map! do |group|
  Enumerator.new do |y|
    stack = [[grid.dup, group.to_a, {}]]
    loop do
      break if stack.empty?

      current_grid, remaining, positioned = stack.shift
      position, *rest = remaining
      traces = potential_traces(current_grid, position)

      traces.each do |trace|
        if rest.empty?
          y << positioned.merge(position => trace)
        else
          stack << [current_grid.merge(position => trace), rest, positioned.merge(position => trace)]
        end
      end
    end
  end.to_a
end

# Reject any trace group solution that includes a trace that forms a loop
# If when group only has a single solution apply it as the only valid solution
# Repeat in a loop until all invalid solutions have been rejected

MOVES = {
  "─" => {
    V[1, 0] => V[1, 0]
  },
  "│" => {
    V[0, 1] => V[0, 1]
  },
  "┌" => {
    V[0, -1] => V[1, 0]
  },
  "┐" => {
    V[1, 0] => V[0, 1]

  },
  "┘" => {
    V[1, 0] => V[0, -1]
  },
  "└" => {
    V[0, 1] => V[1, 0]
  }
}.transform_values do |v|
  v.merge(v.invert.to_h { |k, v| [k * -1, v * -1] })
end

loop do
  size = grouped.size

  grouped.each do
    it.reject! do |layout|
      current_grid = grid.merge(**layout)

      # Could speed up by not searching coordinates already checked
      layout.keys.any? do |start|
        cursor = start
        direction = MOVES[current_grid[cursor]].keys.first
        visited = Set.new

        # Could speed up by caching start and end of known traces
        loop do
          direction = MOVES[current_grid[cursor]][direction]
          cursor += direction

          break false if current_grid[cursor] == "."
          break true if visited.include?(cursor)

          visited << cursor
        end
      end
    end
  end

  grouped.delete_if do
    grid.merge!(**it.first) if it.size == 1
  end

  break if size == grouped.size
end

# Calculate score

grid.sum do |pos, tile|
  p = 1 + pos[1] + (1000 * pos[0])

  s = {
    "│" => 2,
    "─" => 3,
    "┌" => 5,
    "┐" => 7,
    "└" => 11,
    "┘" => 13,
    "." => 0,
    nil => 0
  }[tile]
  s * p
end.then { pp it }
