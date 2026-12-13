# This script defines the core extension methods that make Radix numbers
# from Ruby's own objects. They go one of two ways:
#
# * `#to_radix`, on Integer and Float, takes a number's value and writes
#   it in a base: `10.to_radix(16)` is ten in base 16, "A".
#
# * `#from_radix`, on String and Array, takes digits and reads them in a
#   base: `"10".from_radix(16)` is the digits 1 and 0 in base 16, sixteen.
#
# `#b` is a short form of both, except on String, where it clashes with
# Ruby's own `String#b` (issue #10) and is deprecated.

##
# Adds #to_radix, and its short form #b, to make Radix numbers from floats.
class ::Float

  ##
  # Takes a Ruby Float and makes it into a Radix::Float in the given base.
  # The value stays the same; the base is how it is written.
  #
  #   0.5.to_radix(2).to_s  #=> "0.1"
  #
  # @param [Fixnum, Array<String>] base
  #   The desired base.
  #
  # @return [Radix::Float]
  def to_radix(base)
    Radix::Float.new(self, base)
  end

  alias_method :b, :to_radix
end

##
# Adds #to_radix, and its short form #b, to make Radix numbers from
# integers.
class ::Integer

  ##
  # Takes a Ruby Integer and makes it into a Radix::Integer in the given
  # base. The value stays the same; the base is how it is written.
  #
  #   255.to_radix(16).to_a                    #=> [15, 15]
  #   255.to_radix(16).to_s(Radix::BASE::B16)  #=> "FF"
  #
  # @param [Fixnum, Array<String>] base
  #   The desired base.
  #
  # @return [Radix::Integer]
  def to_radix(base)
    Radix::Integer.new(self, base)
  end

  alias_method :b, :to_radix
end

##
# Adds #from_radix to make Radix numbers from strings of digits.
class ::String

  # Ruby's own `String#b`, which returns a copy of the string in ASCII-8BIT
  # encoding. It is kept under this name, because Radix's `#b` takes over
  # when it is given a base.
  alias :ascii :b unless method_defined?(:ascii)

  ##
  # Reads the string as digits in the given base, and makes it into a
  # Radix::Integer, or a Radix::Float if the string has a "." in it.
  #
  #   "10".from_radix(16).to_i  #=> 16
  #
  # @param [Fixnum, Array<String>] base
  #   The base the digits are in.
  #
  # @return [Radix::Integer, Radix::Float]
  def from_radix(base)
    if index('.')
      Radix::Float.new(self, base)
    else
      Radix::Integer.new(self, base)
    end
  end

  ##
  # Without a base this is Ruby's own `String#b`, and returns a copy of
  # the string in ASCII-8BIT encoding.
  #
  # @deprecated With a base, use #from_radix instead. Radix's `#b` clashes
  #   with Ruby's own `String#b`. To be removed in Radix 3.0.
  #
  # @return [String, Radix::Integer, Radix::Float]
  def b(base=nil)
    return ascii unless base
    warn "String#b with a base is deprecated, because it clashes with Ruby's own String#b. " \
         "Use String#from_radix instead. It will be removed in Radix 3.0.", uplevel: 1
    from_radix(base)
  end
end

##
# Adds #from_radix, and its short form #b, to make Radix numbers from
# arrays of digits.
class ::Array

  ##
  # Reads the array as digits in the given base, and makes it into a
  # Radix::Integer, or a Radix::Float if the array has a "." in it.
  #
  #   [100, 10].from_radix(256).to_i  #=> 25610
  #
  # @param [Fixnum, Array<String>] base
  #   The base the digits are in.
  #
  # @return [Radix::Integer, Radix::Float]
  def from_radix(base)
    if index('.')
      Radix::Float.new(self, base)
    else
      Radix::Integer.new(self, base)
    end
  end

  alias_method :b, :from_radix
end
