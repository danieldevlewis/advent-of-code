# frozen_string_literal: true

require "matrix"

V = Vector

instructions = ARGF.each_line.map(&:chomp).to_h do |line|
  case line
  when /(\w+) is between (\w+) and (\w+)/
    [Regexp.last_match[1], [:between, *Regexp.last_match[2..]]]
  when /(\w+) is ([+-]?\d+),([+-]?\d+) from (\w+)/
    [Regexp.last_match[1], [:from, Regexp.last_match[4], V[*Regexp.last_match[2..3].map(&:to_i)]]]
  when /(\w+) is at (-?\d+),(-?\d+)/
    [Regexp.last_match[1], [:at, V[*Regexp.last_match[2..4].map(&:to_i)]]]
  else
    raise line
  end
end

coordinates = {}
stack = %w[SHOVEL]

loop do
  break if stack.empty?

  current = stack.pop
  next if coordinates.key?(current)

  instruction = instructions[current]

  case instruction[0]
  when :at
    _, position = instruction
    coordinates[current] = position
  when :from
    _, from, transpose = instruction
    position = coordinates[from]
    if position
      coordinates[current] = position + transpose
    else
      stack << current
      stack << from
    end
  when :between
    _, a, b = instruction
    pos_a = coordinates[a]
    pos_b = coordinates[b]

    unless pos_a && pos_b
      stack << current
      stack << a unless pos_a
      stack << b unless pos_b
      next
    end

    coordinates[current] = ((pos_b - pos_a) / 2) + pos_a
  end
end

pp coordinates["SHOVEL"]
