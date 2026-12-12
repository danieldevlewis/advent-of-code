# frozen_string_literal: true

require "debug"
require_relative "../helpers/guassian"

V = Vector

instructions =
  ARGF.read
    .each_line(chomp: true)
    .map do |line|
      case line
      when /(\w+) is between (\w+) and (\w+)/
        [:between, Regexp.last_match[1], *Regexp.last_match[2..]]
      when /(\w+) is ([+-]?\d+),([+-]?\d+) from (\w+)/
        [:from, Regexp.last_match[1], Regexp.last_match[4], V[*Regexp.last_match[2..3].map(&:to_i)]]
      when /(\w+) is at (-?\d+),(-?\d+)/
        [:at, Regexp.last_match[1], V[*Regexp.last_match[2..4].map(&:to_i)]]
      else
        raise line
      end
    end

locations = instructions.flat_map do
  case it[0]
  when :from
    [it[1], it[2]]
  when :between
    [it[1], it[2], it[3]]
  when :at
    [it[1]]
  end
end.uniq

[0, 1].map do |i|
  instructions.map do
    row = Array.new(locations.count + 1).fill(0)

    case it[0]
    when :from
      # A = B + 1
      # A - B = 1
      row[-1] = it[3][i]
      row[locations.index(it[1])] = 1
      row[locations.index(it[2])] = -1
    when :between
      # A = (B - C)/2 + C
      # A - C = (B - C)/2
      # 2A - 2C = B - C
      # 2A - C - B = 0
      row[locations.index(it[1])] = 2
      row[locations.index(it[2])] = -1
      row[locations.index(it[3])] = -1
    when :at
      # A = 1
      row[locations.index(it[1])] = 1
      row[-1] = it[2][i]
    end

    row
  end
end.map { Matrix[*it].gaussian_solve }.map { it[locations.index("X")].to_i }.then { puts it.join(",") }
