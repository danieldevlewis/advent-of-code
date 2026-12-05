# frozen_string_literal: true

buttons = ARGF.read.chomp.split.map { it[1...-1] }.to_h do |text|
  [
    text,
    case text
    when /^\*(\d+)/
      [:*, Regexp.last_match[1].to_i]
    when %r{^/(\d+)}
      [:/, Regexp.last_match[1].to_i]
    when /^(\d+)->(\d+)/
      [:replace_digits, *Regexp.last_match[1..]]
    when /oct/
      [:oct]
    when /bksp/
      [:bksp]
    else
      [:append, text.to_i]
    end
  ]
end

class Integer
  def replace_digits(from, to)
    to_s.tr(from.to_s, to.to_s).to_i
  end

  def oct
    to_s(8).to_i
  end

  def bksp
    to_s[0...-1].to_i
  end

  def append(i)
    return i if zero?

    (to_s + i.to_s).to_i
  end
end

found = Set.new
queue = [0]

loop do
  break if queue.empty?

  value = queue.pop
  buttons.each_value do |(op, *args)|
    n = value.public_send(op, *args)

    next if found.include?(n)

    found << n
    queue << n if n <= 9999
  end
end

pp found.select { it <= 9999 }.sum
