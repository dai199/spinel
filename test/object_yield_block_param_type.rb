# A method the program adds to Object, called with a block on a value of a
# builtin class: the block's parameter is what the method yields, not what the
# block's body alone suggests (`v << "b"` read a String as an Array).
class Object
  def with_text
    text = +"a"
    answer = yield text
    [text, answer]
  end

  def with_list
    list = [1]
    answer = yield list
    [list, answer]
  end

  def with_table
    table = {}
    yield table
    table
  end
end

p 3.with_text { |v| v << "b" }
p((2**70).with_text { |v| v << "b" })
p true.with_text { |v| v << "b" }
p [1].with_text { |v| v << "b" }
p({ a: 1 }.with_text { |v| v << "b" })
p (1..2).with_text { |v| v << "b" }
p Time.at(0).with_text { |v| v << "b" }
p(/a/.with_text { |v| v << "b" })
p Object.with_text { |v| v << "b" }
p proc { 1 }.with_text { |v| v << "b" }
p "s".with_text { |v| v << "b" }
p :s.with_text { |v| v << "b" }
p 1.5.with_text { |v| v << "b" }
p nil.with_text { |v| v << "b" }
p 3.with_text { |v| v.concat("c", "d") }
p 3.with_list { |v| v << 2 }
p [0].with_list { |v| v << 3 }
p 3.with_table { |v| v[:k] = 1 }
p [0].with_table { |v| v["k"] = [1] }

# So are the parameters of a block handed on to a method on a builtin value...
class Object
  def seven = yield(7)
  def text_then_seven(&b)
    yield "a"
    2.seven(&b)
  end
end
"s".text_then_seven { |v| p v }
3.text_then_seven { |v| p v }

# ...of one given to a class method called on a class in a variable...
class First
  def self.with_name
    name = +"f"
    yield name
    name
  end
end

class Second
  def self.with_name
    name = +"s"
    yield name
    name
  end
end

class Only
  def self.with_label
    label = +"o"
    yield label
    label
  end
end

class OnlyBelow < Only; end

def named(k) = k.with_name { |v| v << "!" }
def labeled(k) = k.with_label { |v| v << "!" }
p named(First), named(Second), labeled(Only)
[First, Second].each { |k| p k.with_name { |v| v << "?" } }
[Only, OnlyBelow].each { |k| p k.with_label { |v| v << "?" } }

# ...and of a super's own block.
class Base
  def fill
    text = +"b"
    yield text
    text
  end
end

class Args < Base
  def fill = super() { |v| v << "x" }
end

class Bare < Base
  def fill
    super { |v| v << "y" }
  end
end
p Args.new.fill, Bare.new.fill { }
