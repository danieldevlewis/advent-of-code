# frozen_string_literal: true

p ARGF.each_line.map(&:to_i).tally.sort_by { -_2 }.take(3).map(&:first).inject(:*)
