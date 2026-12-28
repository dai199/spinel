# A Kernel call that is a parameter's default, on main, where the method is undefined later: the call that leaves the parameter
# out asks for it as any other call does.
def self.f(x = Integer("7")) = x

p f

class << self
  undef_method :Integer
end

begin
  p f
rescue NoMethodError
  puts "missing"
end
