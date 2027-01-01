# A send by a name only the run knows, on a value that may be a class with its own method of a name a builtin class
# answers with a block: the class's own method runs (it was NoMethodError, for the class and the Array alike).
class Own
  def self.max(a = 1, &b) = "Own.max #{a}"
  def self.select(*a) = "Own.select #{a} #{block_given? ? yield(a.size) : :none}"
end
def call(s, op, *a, &b) = s.send(op, *a, &b)
p call(Own, :max)
p call([3, 9], :max)
p call([3, 9], ARGV.empty? ? :max : :min, 1)
p call(Own, :select, 4) { |n| n + 1 }
p call([3, 9], :select) { |n| n > 4 }

# ...and from a method_missing, which may be handed the name by its own send
class Proxy
  def initialize(s) = @s = s
  def method_missing(name, *args, &block) = @s.public_send(name, *args, &block)
  def respond_to_missing?(name, priv = false) = true
end
class Plain; end
[Plain, Own, Proxy.new(Own), [3, 9]].each do |s|
  x = Proxy.new(s)
  begin
    p x.max(1)
    p x.send([:max][ARGV.size], 2)
  rescue NoMethodError => e
    puts e.class
  end
end
