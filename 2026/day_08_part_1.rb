# frozen_string_literal: true

seed, password_start, password_length = ARGF.each_line.map(&:chomp).map { it.split(":")[1].strip }
password_start = password_start.to_i
password_length = password_length.to_i

min_length = password_length + password_start

(1..).lazy.each do |i|
  break if seed.size >= min_length

  seed += seed[i - 1, i].reverse
end

pp seed[password_start - 1, password_length]
