# frozen_string_literal: true

barcode = ARGF.read.split("\n").join

(1..).lazy.find do |c|
  slices = barcode.chars.each_slice(c).to_a.map { it.fill("?", it.length, c) }

  slices.combination(2).all? do |s1, s2|
    s1.zip(s2).all? { |(a, b)| a == "?" || b == "?" || a == b }
  end
end.then { pp it }
