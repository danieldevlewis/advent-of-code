# frozen_string_literal: true

seed, password_start, password_length = ARGF.each_line.map(&:chomp).map { it.split(":")[1].strip }
password_start = password_start.to_i + 100_000_000_000_000
password_length = password_length.to_i
min_length = password_length + password_start

# Number of iterations required. I suspect there is a formula for calculation this
iterations = (1..).each_with_object([seed.size, 0]) do |i, memo|
  break memo[1] if memo[0] > min_length

  memo[0] += i
  memo[1] += 1
end

size = seed.size
(1..).lazy.each do |i|
  # We only need to build the seed up to the length of the number of required iterations * 2
  seed += seed[i - 1, i].reverse if size < (iterations * 2)
  size += i

  if size >= min_length
    slice = seed[i - 2, i - 1].reverse + seed[i - 1, i].reverse
    break slice[(password_start - size - 1)..(password_start + password_length - size - 2)]
  end
end.then { puts it }
