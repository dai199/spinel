# A machine's block runs on the machine through a method that hands it on. `state` in it is split for a proxy's
# method_missing, whose class the block's self may be as far as the analysis knows, and that arm is no sign that the
# self has a method_missing.
class Proxy
  attr_accessor :opts
  def initialize(opts, keys, src)
    @keys = keys
    @src = src
    @opts = opts
  end
  def method_missing(name, *args, &block)
    if @keys.include?(name)
      opts[name] = Array(opts[name])
      opts[name] << block if block
      opts[name] += Array(args)
    else
      @src.send(name, *args, &block)
    end
  end
end
class Ev
  attr_reader :opts, :tr
  def initialize(n, opts = {}, &block)
    @n = n
    @tr = []
    @opts = opts
    add(opts, [:guard, :after], &block) if block
  end
  def add(o, keys, &block)
    px = Proxy.new(o, keys, self)
    px.instance_eval(&block)
    @opts = px.opts
  end
  def transitions(d = nil, &b) = @tr << d
  def fire(rec)
    Array(@opts[:guard]).map { |g| Inv.new(g, rec).call }
  end
end
class Inv
  def initialize(s, r)
    @s = s
    @r = r
  end
  def call
    case @s
    when Symbol then @r.send(@s)
    when Proc then run
    end
  end
  def run
    return @r.instance_exec(&@s) if @s.arity == 0
    @r.instance_exec(1, &@s)
  end
end
class Base
  attr_reader :states, :evs
  def initialize(k, n, o = {})
    @k = k
    @n = n
    @o = o
    @states = []
    @evs = {}
  end
  def state(*a) = @states << a[0]
  def event(x, o = {}, &b) = @evs[x] = Ev.new(x, o, &b)
  def configure(k, v) = @o[k] = v
  attr_accessor :column
end
class Art
  def self.mach(*args, &block)
    if args[0].is_a?(Symbol) || args[0].is_a?(String)
      n = args[0].to_sym
      o = args[1] || {}
    else
      n = :default
      o = args[0] || {}
    end
    @m ||= {}
    if @m[n]
      o.each do |k, v| @m[n].send("#{k}=", v) end
    else
      @m[n] = Base.new(self, n, o)
    end
    @m[n].instance_eval(&block) if block
    @m[n]
  end
  def ok = true
  mach column: :status do
    state :draft, initial: true
    state :pub
    event :go do transitions from: :a, to: :b end
    event(:g2) { guard :ok
      transitions from: :b }
  end
end
x = Art.new
p x.class.mach.states.size
ks = [Art, Base]
p ks[0].mach.states.size
m = Art.mach
p m.states, m.evs[:go].tr, m.evs[:g2].fire(Art.new)
