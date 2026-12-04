# frozen_string_literal: true

trees = ARGF.each_line.map(&:chomp).flat_map.with_index do |row, y|
  row.chars.map.with_index do |c, x|
    [x, y] if c == "#"
  end
end.compact.then { Set.new(it) }

range_x = Range.new(*trees.map { it[0] }.minmax)
range_y = Range.new(*trees.map { it[1] }.minmax)

trees.sum do |v|
  (1..(range_x.max - v[0])).sum do |x|
    (0..(range_y.max - v[1])).count do |y|
      next false if x == 0 && y == 0

      p = [v[0] + x, v[1] + y]
      next false unless trees.include?(p)

      p = [p[0] - y, p[1] + x]
      next false unless trees.include?(p)

      p = [p[0] - x, p[1] - y]
      next false unless trees.include?(p)

      true
    end
  end
end.then { p it }
