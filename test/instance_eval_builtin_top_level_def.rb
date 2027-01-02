# A bare call in an instance_eval on a builtin value reaches a top-level def, which every object has, and not a method of
# that name of the class the block is written in.
def name_of(x = 1, k: 0) = "top#{x}#{k}"
def with_block(x = 1, &b) = "top#{x}#{b.call}"
def label = "top"
def each_of(*a) = a.each { |x| yield x }

class Host
  def name_of(x = 0) = "Host#{x}"
  def with_block(*) = "Host"
  def each_of(*) = :host
  def self.label = "Host"
  def self.go = 7.instance_eval { label }

  def run
    b = proc { "b" }
    a = [3]
    p name_of, 7.instance_eval { name_of }, "s".instance_eval { name_of(2) }
    p [1].instance_eval { name_of(2, k: 3) }, 7.instance_eval { name_of(*a) }
    p 7.instance_eval { with_block(&b) }, 7.instance_eval { with_block(2) { "lit" } }, 7.instance_eval { name_of(k: self) }
    7.instance_eval { each_of(1, 2) { |x| p [x, self] } }
    p 7.instance_exec(5) { |n| name_of(name_of(n)) }
    p 1.5.instance_eval { [1, 2].map { |i| name_of(i) } }
    p :s.instance_eval { name_of.size + size }
  end
end
Host.new.run
p Host.go
