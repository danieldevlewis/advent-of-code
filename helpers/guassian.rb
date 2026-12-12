# frozen_string_literal: true

require "debug"
require "matrix"

# A rather slow guassian elimination solver
class Matrix
  def row_echelon
    rows = to_a

    max_column = rows[0].length - 2
    column_cursor = 0
    locked_rows = []
    loop do
      break if column_cursor == max_column

      rows.sort! do |a, b|
        catch(:done) do
          (0...a.length).each do |i|
            throw :done, -1 if b[i].zero? && !a[i].zero?
            throw :done, 1 if !b[i].zero? && a[i].zero?
          end
          0
        end
      end

      keep, *reduce = rows.select do |row|
        (0...column_cursor).all? { row[it].zero? } && !row[column_cursor].zero?
      end

      reduce.each do
        multiple = [it[column_cursor], keep[column_cursor]].then do
          it.all?(Integer) ? Rational(*it) : it.reduce(:/)
        end

        it.map!.with_index { |v, i| v - (keep[i] * multiple) }.map! { it.zero? ? 0 : it }
      end

      rows.delete(keep)
      locked_rows << keep if keep

      column_cursor += 1
    end

    locked_rows + rows
  end

  def gaussian_solve
    rows = row_echelon

    solution = Array.new(rows.size)

    rows.reverse_each do |row|
      index = row.index { !it.zero? }
      next if index.nil? || index == row.length - 1
      next unless solution[index].nil?

      solved = ((index + 1)...(row.length - 1)).sum do
        next 0 if row[it].zero?
        break nil if solution[it].nil?

        row[it] * solution[it]
      end

      solution[index] = (row.last - solved) / row[index] if solved
    end

    solution
  end
end

# pp Matrix[
#   [1, 3, 1, 9],
#   [1, 1, -1, 1],
#   [3, 11, 5, 35]
# ].gaussian_solve
#
# pp Matrix[
#  [2, 1, -1, 8],
#  [-3, -1, 2, -11],
#  [-2, 1, 2, -3]
# ].gaussian_solve
#
# pp Matrix[
#  [9, 3, 4, 7],
#  [4, 3, 4, 8],
#  [1, 1, 1, 3]
# ].gaussian_solve
#
# pp Matrix[
#  [2, 3, -1, 0, 20],
#  [-6, -5, 0, 2, -45],
#  [2, -5, 6, -6, -3],
#  [4, 2, 2, -3, 30]
# ].gaussian_solve
#
# pp Matrix[[1, 0, 0, 0, 0, 0, 0, 0, 0, 10_606],
#           [-1, 1, 0, 0, 0, 0, 0, 0, 0, 17],
#           [0, 0, 1, -1, 0, 0, 0, 0, 0, -91],
#           [0, 0, 0, 0, 1, 0, 0, 0, 0, 10_379],
#           [0, 0, 0, 0, 0, 1, -1, 0, 0, 0],
#           [0, 0, 1, 0, 0, 0, 0, 2, -1, 0],
#           [0, 0, 0, 0, 0, 0, 0, 0, 1, 9960],
#           [0, 1, 0, 2, -1, 0, 0, 0, 0, 0]].gaussian_solve
