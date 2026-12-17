# frozen_string_literal: true

grid = ARGF.each_line.map(&:chomp).flat_map.with_index do |line, y|
  line.chars.map.with_index do |char, x|
    next if char == "#"

    [[x, y], char.tr('|\-F7LJ', "│─┌┐└┘")]
  end
end.compact.to_h

def draw(grid)
  xrange = Range.new(*grid.keys.map { it[0] }.minmax)
  yrange = Range.new(*grid.keys.map { it[1] }.minmax)

  yrange.map do |y|
    xrange.map do |x|
      print grid[[x, y]] || "█"
    end
    print "\n"
  end
end

MAP_STATES = {
  "┌" => [
    { [1, 0] => ["┘", "┐", "─"], [0, 1] => ["└", "┘", "│"] },
    { [-1, 0] => [nil, "┐", "┘", "│"], [0, -1] => [nil, "└", "┘", "─"] }
  ],
  "┐" => [
    { [-1, 0] => ["┌", "└", "─"], [0, 1] => ["└", "┘", "│"] },
    { [0, -1] => [nil, "└", "┘", "─"], [1, 0] => [nil, "┌", "└", "│"] }
  ],
  "┘" => [
    { [-1, 0] => ["┌", "└", "─"], [0, -1] => ["┌", "┐", "│"] },
    { [0, 1] => [nil, "┌", "┐", "─"], [1, 0] => [nil, "┌", "└", "│"] }
  ],
  "└" => [
    { [1, 0] => ["┘", "┐", "─"], [0, -1] => ["┌", "┐", "│"] },
    { [0, 1] => [nil, "┌", "┐", "─"], [-1, 0] => [nil, "┐", "┘", "│"] }
  ],
  "─" => [
    { [-1, 0] => ["┌", "└", "─"], [1, 0] => ["┐", "┘", "─"] },
    { [0, 1] => [nil, "┌", "┐", "─"], [0, -1] => [nil, "└", "┘", "─"] }
  ],
  "│" => [
    { [0, -1] => ["┌", "┐", "│"], [0, 1] => ["└", "┘", "│"] },
    { [-1, 0] => [nil, "┘", "┐", "│"], [1, 0] => [nil, "┌", "└", "│"] }
  ]
}

size = 0
loop do
  damaged = grid.select { |_, v| v == "." }.map { it[0] }
  break if size == damaged.size

  size = damaged.size
  damaged.each do |(x, y)|
    grid[[x, y]] = (MAP_STATES.find do |_, rule_sets|
      rule_sets.any? do |rules|
        rules.all? do |(dx, dy), is|
          is.include?(grid[[x + dx, y + dy]])
        end
      end
    end&.first || ".")
  end
end

grid.sum do |(x, y), tile|
  p = 1 + y + (1000 * x)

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
