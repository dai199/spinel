# A send of a run-time name with a splat, on a value that may be a builtin class: the builtin's arm takes the list
# spread, whatever method of the name the program defines elsewhere.
class Doc
  def basename(*a) = [:basename, a]
  def exist?(*a) = [:exist, a]
  def load(*a) = [:load, a]
end

class Call
  attr_reader :on, :args

  def initialize(on, args)
    @on = on
    @args = args
  end

  def run(name) = on.__send__(name, *args)
end

dump = Marshal.dump([1, "two"])
rows = [
  [File, :basename, ["/a/b.rb"]],
  [File, :basename, ["/a/b.rb", ".rb"]],
  [Doc.new, :basename, ["/a/b.rb"]],
  [File, :exist?, ["/no/such/file"]],
  [Doc.new, :exist?, []],
  [Marshal, :load, [dump]],
  [Doc.new, :load, [1, 2]],
]
rows.each { |on, name, args| p Call.new(on, args).run(name) }

begin
  p Call.new(File, []).run(:basename)
rescue ArgumentError => e
  puts e.message
end
