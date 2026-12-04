# frozen_string_literal: true

barcodes = ARGF.read.split("\n")

barcodes.map do |code|
  placeholder_count = code.count("?")
  colours = code.tr("?", "").chars
  next 1 if colours.empty?

  colours.repeated_permutation(placeholder_count).map do |placeholders|
    test_code = code.gsub("?") { placeholders.shift }
    (1..).lazy.find do |c|
      sequence = test_code[0...c]
      sequence *= (test_code.length / sequence.length.to_f).ceil
      sequence.start_with?(test_code)
    end
  end.min
end.sum.then { pp it }
