# frozen_string_literal: true

require "matrix"

V = Vector

instructions = ARGF.each_line.map(&:chomp).to_h do |line|
  from, to = line.split("-")
  [from.to_i, to.split(",").map(&:to_i)]
end

connections = Hash.new { |h, k| h[k] = Set.new }
instructions.each do |from, to|
  to.each do
    connections[from] << it
    connections[it] << from
  end
end

def draw(positions)
  positions = positions.select { |k, _| k.is_a?(Vector) }
  yrange = Range.new(*positions.map { |k, _| k[1] }.minmax)
  xrange = Range.new(*positions.map { |k, _| k[0] }.minmax)

  yrange.each do |y|
    xrange.each do |x|
      # print positions[V[x, y]] ? "X" : " "
      print positions[V[x, y]] || " "
    end
    print "\n"
  end
  print "\n"
end

origin = connections.max_by { |_, v| v.size }[0]
moves = [V[1, 0], V[0, 1], V[-1, 0], V[0, -1]]

SavePoint = Data.define(:positions, :unplaced)
queue = [SavePoint[{ origin => V[0, 0], V[0, 0] => origin }, Set.new(connections.keys).delete(origin)]]

# TODO: rather slow
positions = catch(:done) do
  loop do
    queue.sort_by! { it.unplaced.size }
    queue.shift => { unplaced:, positions: }

    place = unplaced.max_by { (connections[it] - unplaced).size }
    possible = (connections[place] - unplaced).map do |p|
      moves.map { positions[p] + it }.reject { positions.include?(it) }
    end.reduce(:&)

    possible.map do |p|
      new_positions = { **positions, place => p, p => place }
      new_unplaced = unplaced - [place]

      throw :done, new_positions if new_unplaced.empty?

      queue.push SavePoint[new_positions, new_unplaced]
    end
  end
end

grid = positions.select { |k, _| k.is_a?(Vector) }

KNOWN = grid.size == 9 ? [V[11, 20], V[10, 22], V[12, 20]] : [V[47, 30], V[29, 59], V[56, 35]]
ROTATE_RIGHT = Matrix[[0, -1], [1, 0]]
FLIP = Matrix[[1, 0], [0, -1]]

catch(:done) do
  2.times do
    4.times do
      position = grid.key(1)
      transpose = KNOWN[0] - position

      grid.transform_keys! { it + transpose }

      throw :done if KNOWN.each_with_index.all? { |p, i| grid.key?(p) && grid[p] == i + 1 }

      grid.transform_keys! { ROTATE_RIGHT * it }
    end
    grid.transform_keys! { FLIP * it }
  end
end

pp grid.key(grid.size == 9 ? 7 : 2026)
