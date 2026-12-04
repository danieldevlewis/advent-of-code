# frozen_string_literal: true

trees = ARGF.each_line.map(&:chomp).flat_map.with_index do |row, y|
  row.chars.map.with_index do |c, x|
    [x, y] if c == "#"
  end
end.compact.then { Set.new(it) }

range_x = Range.new(*trees.map { it[0] }.minmax)
range_y = Range.new(*trees.map { it[1] }.minmax)

trees.sum do |v|
  (1..[range_x.max - v[0], range_y.max - v[1]].min).count do |i|
    trees >= Set[[v[0] + i, v[1] + i], [v[0] + i, v[1]], [v[0], v[1] + i]]
  end
end.then { p it }
