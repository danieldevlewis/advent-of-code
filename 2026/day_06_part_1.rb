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
      print positions[V[x, y]] ? "X" : " "
    end
    print "\n"
  end
  print "\n"
end

origin = connections.max_by { |_, v| v.size }[0]
moves = [V[1, 0], V[0, 1], V[-1, 0], V[0, -1]]

SavePoint = Data.define(:positions, :unplaced)
queue = [SavePoint[{ origin => V[0, 0], V[0, 0] => origin }, Set.new(connections.keys).delete(origin)]]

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
yrange = Range.new(*grid.map { |k, _| k[1] }.minmax)
xrange = Range.new(*grid.map { |k, _| k[0] }.minmax)

p grid[V[((xrange.max - xrange.min) / 2) + xrange.min, ((yrange.max - yrange.min) / 2) + yrange.min]]

# TODO: This should be able to do this part with this faster distance calculator
#
# def find_distances(origin, connections)
#   distances = { origin => 0 }
#   queue = [origin]
#   distance = 0
#   loop do
#     distance += 1
#     node = queue.shift
#     connections[node].each do |n|
#       next if distances.key?(n)
#
#       distances[n] = distance
#       queue << n
#     end
#     break if queue.empty?
#   end
#
#   distances
# end
