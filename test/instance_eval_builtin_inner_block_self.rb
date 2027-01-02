# A block written in an instance_eval on an Integer, and run by another object's instance_eval whose class is known only
# after that one is expanded (an ivar's): its self is that object, and the Integer where it is called plainly. A name the
# self lacks is the top-level def's, not the method of the class the block is written in.
def name_of(x = 1) = "top#{x}"
class A
  def hi = "A"
end
class B
  def hi = "B"
  def name_of(x = 0) = "B#{x}"
end

class Keeper
  def step(&b) = @b = b
end

class Host
  def initialize
    @a = A.new
    @b = B.new
  end

  def name_of(x = 0) = "Host#{x}"
  def keep(&b) = b

  def one(p)
    p @a.instance_eval(&p)
  end

  # another class keeps the block of these, Host runs it in place
  def step = yield

  def go(p)
    puts @a.instance_eval(&p), @b.instance_eval(&p), p.call
  end

  def run
    h = self
    7.instance_eval { h.one(proc { self.class }) }
    7.instance_eval { h.one(proc { hi }) }
    7.instance_eval { h.go(h.keep { self.class }) }
    "text".instance_eval { h.go(h.keep { respond_to?(:hi) ? hi : upcase }) }
    [1, 2].instance_exec(3) { |n| h.go(h.keep { "#{n} #{self.class}" }) }
    7.instance_eval { h.go(h.keep { name_of }) }
    7.instance_eval { h.go(h.keep { name_of(5) }) }
    7.instance_eval { h.go(h.keep { h.keep { self.class } }.call) }
    p 7.instance_eval { h.step { self } }
    7.instance_eval { puts [1, 2].map { |i| self + i }.inspect }
  end
end
Host.new.run
