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
