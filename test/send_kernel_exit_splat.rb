# A send by a run-time name with a splat reaches Kernel's abort and throw,
# which no builtin class has a method of, on a receiver of any class.
class Rec
  def ok(*a, **k) = [a, k]
end

def go(r, name, *args) = r.send(name, *args)
def kw(r, name, args, opts) = r.send(name, *args, **opts)
def blk(r, name, *args, &b) = r.send(name, *args, &b)

p go(Rec.new, ARGV[0] || :ok, 1, 2)
p kw(Rec.new, ARGV[0] || :ok, [1], { a: 2 })

boxed = [Rec.new, 1, "s", nil]
boxed.each do |r|
  begin
    go(r, :abort, "bye")
  rescue SystemExit => e
    p [e.status, e.message]
  end
  begin
    kw(r, :abort, ["kw"], {})
  rescue SystemExit => e
    p [e.status, e.message]
  end
  p catch(:done) { go(r, :throw, :done, 5) }
  p catch(:done) { go(r, :throw, :done) }
  p catch(:done) { blk(r, :throw, :done, 6) { 7 } }
  begin
    go(r, :throw)
  rescue ArgumentError => e
    puts e.message
  end
  begin
    go(r, :abort, "a", "b")
  rescue ArgumentError => e
    puts e.message
  end
end
