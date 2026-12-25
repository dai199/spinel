# rbs_inline: enabled
# A `[]` on a value that may be a Hash, an Array, a String, a Proc or a program's own object, held beside the Class
# object of a class below Array or of Dir: an index, not a class method of that class, in a method a signature says
# returns a String.
class Page < Array
end

class Env
  def initialize(h) = @h = h
  def [](k) = @h.fetch(k)
end

class Headers
  # @rbs env: untyped
  def initialize(env)
    @env = env
  end

  # @rbs key: untyped
  # @rbs return: String?
  def [](key)
    @env[key]
  end

  # @rbs key: untyped
  # @rbs return: String?
  def get(key)
    return @env[key] if key
    "none"
  end
end

vals = [{ "A" => "x" }, Page]
p Headers.new(vals[0])["A"], Headers.new(vals[0])["B"]
vals = [["y", "z"], Page]
p Headers.new(vals[0])[1], Headers.new(vals[0]).get(0), Headers.new(vals[0]).get(nil)
vals = ["uvw", Page]
p Headers.new(vals[0])[1]
vals = [Env.new({ "A" => "own" }), Page]
p Headers.new(vals[0])["A"]
vals = [->(k) { k + "!" }, Page]
p Headers.new(vals[0])["A"]
vals = [{ "A" => "x" }, Dir, Fiber, Set]
p Headers.new(vals[0])["A"], Headers.new(vals[0]).get("A")

# the maker still answers where the value is the class
def pick(i) = [Page, 5][i]
v = pick(0)[3, 4]
p v.class, v
class Made
  # @rbs return: String
  def ok
    begin
      pick(0)[3, 4]
    rescue NoMethodError
      "rescued"
    else
      "ok"
    end
  end
end
p Made.new.ok
