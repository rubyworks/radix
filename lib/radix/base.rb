module Radix

  ##
  # Namespace for common bases defined as reusable constants.
  #
  module BASE
    # Array of chars 0 - 9
    B10 = ('0'..'9').to_a
    # Array of chars 0 - 9 + X + E
    B12 = B10 + ['X', 'E']
    # Array of chars 0 - 9 + A - F
    B16 = B10 + ('A'..'F').to_a
    # Array of chars 0 - 9 + A - Z
    B36 = B10 + ('A'..'Z').to_a
    # Array of chars 0 - 9 + A - Z + a - x
    B60 = B36 + ('a'..'x').to_a
    # Array of chars 0 - 9 + A - Z + a - z
    B62 = B36 + ('a'..'z').to_a
    # Array of chars 0 - 9 + a - f
    HEX = B10 + ('a'..'f').to_a
  end

  ##
  # Radix::Base is a base's set of digits. Use it to convert a number
  # written in one set of digits into another in a single step, and to
  # encode strings of bytes in a base and decode them again.
  #
  # The number classes, Radix::Integer, Radix::Float and Radix::Rational,
  # accept a Radix::Base wherever they take an array of characters.
  #
  # @example Convert to string notation up to base 62
  #   b10 = Radix::Base.new(10)
  #   b10.convert("10", 62)  #=> "62"
  #
  # @example Odd notations
  #   qwerty = Radix::Base.new(%w{Q W E R T Y U I O P})
  #   qwerty.convert("FF", 16)  #=> "EYY"
  #
  # @example Encode and decode bytes
  #   b62 = Radix::Base.new(62)
  #   b62.decode(b62.encode("\x00hi"))  #=> "\x00hi"
  #
  # @!attribute [r] chars
  #   @return [Array<String>] The ASCII character set in use.
  # @!attribute [r] base
  #   @return [Integer] The base level in use.
  # @!attribute [r] values
  #   @example Testing base hash default values.
  #     > test = Radix::Base.new(36)
  #     > test.values["F"]
  #     15
  #     > test.values["5"]
  #     5
  #     > test.values["Y"]
  #     34
  #     > test.values["YY"]
  #     nil       # Fails because "YY" is not a key in the +values+ hash.
  #   @return [Hash{String=>Integer}]
  #     A hash of characters and their respective value.
  class Base

    ##
    # The characters for this base level.
    #
    # @return [Array<String>] The ASCII character set in use.
    attr :chars

    ##
    # The base of this instance.
    #
    # @return [Integer] The base level in use.
    attr :base

    ##
    # Hash of characters and values.
    #
    # @return [Hash{String=>Integer}]
    #   A hash of characters and their respective value.
    attr :values

    ##
    # New Radix using +chars+ representation.
    #
    # @param [Array<String>, Range, Integer] chars
    #   The digits of the base, lowest first, each a different character.
    #   Or a number from 2 to 62, for the first that many of BASE::B62.
    #
    # @raise [ArgumentError] If a number is outside 2 to 62, if there are
    #   fewer than two characters, or if a character is repeated.
    #
    # @return [void]
    def initialize(chars=BASE::B62)
      if ::Numeric === chars
        size = chars.to_i
        unless size == chars && size.between?(2, BASE::B62.size)
          raise ArgumentError, "a base given as a number must be from 2 to " \
                               "#{BASE::B62.size}; for others, give its characters (got #{chars})"
        end
        chars = BASE::B62[0...size]
      end
      @chars = chars.map{ |c| c.to_s }
      if @chars.size < 2
        raise ArgumentError, "a base needs at least two characters (got #{@chars.size})"
      end
      repeated = @chars.tally.select{ |_, n| n > 1 }.keys
      unless repeated.empty?
        raise ArgumentError, "each character of a base must be different " \
                             "(repeated: #{repeated.join(' ')})"
      end
      @base   = @chars.size
      @values = @chars.each_with_index.to_h
    end

    ##
    # Convert a value of given radix_base to that of the base instance.
    #
    # @param [String, Numeric, Array<String>] number
    #   The value in "radix_base" context.
    #
    # @param [Radix::Base, Integer] radix_base
    #   Numeric for the radix or instance of Radix::Base.
    #
    # @example Convert Testing (Binary, Decimal, Hex)
    #   > b = Radix::Base.new(2)
    #   > d = Radix::Base.new(10)
    #   > h = Radix::Base.new(16)
    #   > d.convert("A", h)
    #   "10"
    #   > h.convert("A", d)
    #   TypeError: "A" is not a digit in base 10 (0123456789)
    #   > h.convert(10, d)
    #   "A"
    #   > h.convert(10, 10)
    #   "A"
    #   > b.convert(10, d)
    #   "1010"
    #   > b.convert(10, h)
    #   "10000"
    #
    # @raise [TypeError] If +number+ has a character that isn't a digit of
    #   +radix_base+.
    #
    # @return [String] representation of "number" in self.base level.
    def convert(number, radix_base)
      radix_base = Radix::Base.new(radix_base) unless Radix::Base === radix_base
      case number
      when ::String, ::Numeric
        digits = number.to_s.split(//)
      else
        digits = number
      end

      digits = Radix.convert_base(radix_base.digit_values(digits), radix_base.base, base)
      digits.map{ |digit| chars[digit] }.join
    end

    ##
    # Same as Radix.convert_base.
    #
    # @param [Array<Integer>] digits
    #   Array of values for each digit of source base.
    #
    # @param [Integer] from_base
    #   Source Base
    #
    # @param [Integer] to_base
    #   Destination Base
    #
    # @return [Array<Integer>] The value of digits in from_base converted as to_base.
    def convert_base(digits, from_base, to_base)
      Radix.convert_base(digits, from_base, to_base)
    end

    ##
    # Encode a string of bytes in this base.
    #
    # Each leading zero byte becomes a leading zero digit, as in Base58,
    # so that #decode gives back exactly the bytes that were encoded.
    #
    # @param [String] byte_string
    #   The bytes to encode.
    #
    # @return [String] Encoded string, in the digits of this base.
    def encode(byte_string)
      bytes  = byte_string.unpack("C*")
      zeros  = bytes.take_while{ |b| b.zero? }.size
      bytes  = bytes.drop(zeros)
      digits = bytes.empty? ? [] : Radix.convert_base(bytes, 256, base)
      (chars[0] * zeros) + digits.map{ |d| chars[d] }.join
    end

    ##
    # Decode a string that was encoded in this base.
    #
    # @param [String] encoded
    #   Encoded string, in the digits of this base.
    #
    # @raise [TypeError] If +encoded+ has a character that isn't a digit
    #   of this base.
    #
    # @return [String] The bytes, as a binary (ASCII-8BIT) string. If they
    #   are text, use String#force_encoding to say how it is encoded.
    def decode(encoded)
      digits = digit_values(encoded.split(//))
      zeros  = digits.take_while{ |d| d.zero? }.size
      digits = digits.drop(zeros)
      bytes  = digits.empty? ? [] : Radix.convert_base(digits, base, 256)
      ([0] * zeros + bytes).pack("C*")
    end

  protected

    ##
    # The value of each digit.
    #
    # @param [Array<String>] digits
    #   Characters of this base.
    #
    # @raise [TypeError] If a character isn't a digit of this base.
    #
    # @return [Array<Integer>] The value of each digit.
    def digit_values(digits)
      digits.map do |digit|
        @values.fetch(digit) do
          raise TypeError, "#{digit.inspect} is not a digit in base #{base} (#{chars.join})"
        end
      end
    end

  end

  ##
  # Convert a number of from_base as to_base.
  #
  # @param [String, Numeric, Array<String>] number
  #   The value in context of "radix_base".
  #
  # @param [Integer, Radix::Base] from_base
  #   Source Base
  #
  # @param [Integer, Radix::Base] to_base
  #   Destination Base
  #
  # @return [String]
  #   The value of `digits` in `from_base` converted into `to_base`.
  def self.convert(number, from_base, to_base)
    from_base = Radix::Base.new(from_base) unless Radix::Base === from_base
    to_base   = Radix::Base.new(to_base)   unless Radix::Base === to_base
    to_base.convert(number, from_base)
  end

  ##
  # Convert any base to any other base, using array of Integers. Indexes of
  # the array correspond to values for each column of the number in from_base
  #
  # @param [Array<Integer>] digits
  #   Array of values for each digit of source base.
  #
  # @param [Integer] from_base
  #   Source Base
  #
  # @param [Integer] to_base
  #   Destination Base
  #
  # @raise [ArgumentError] If either base is less than 2.
  #
  # @return [Array<Integer>] The value of digits in from_base converted as to_base.
  def self.convert_base(digits, from_base, to_base)
    unless from_base >= 2 && to_base >= 2
      raise ArgumentError, "bases must be 2 or more (got #{from_base} and #{to_base})"
    end
    bignum = 0
    digits.each { |digit| bignum = bignum * from_base + digit }
    converted = []
    until bignum.zero?
      bignum, digit = bignum.divmod(to_base)
      converted.push(digit)
    end
    converted << 0 if converted.empty?  # zero is the single digit 0
    converted.reverse
  end

end
