# Radix Integer

Radix provides an Integer class for working with integers in various bases.

    require 'radix'

## Initialization

Radix::Integer's initializer can accept either an Integer, String or
Array as a value and an integer base.

Give an integer value, it will automatically be converted to the base
specified.

    check do |integer, base, digits|
      r = Radix::Integer.new(integer, base)
      r.digits.assert == digits
    end

    ok  8,  2, [1,0,0,0]
    ok  4,  2, [1,0,0]
    ok  8, 10, [8]
    ok 10, 10, [1, 0]
    ok  8, 16, [8]
    ok 16, 16, [1, 0]

Where as a String value is taken to already be in the base given.

    ok "1000", 2, [1,0,0,0]
    ok  "100", 2, [1,0,0]

    ok  "8", 10, [8]
    ok "10", 10, [1, 0]
    ok  "8", 16, [8]
    ok "10", 16, [1, 0]

And an Array is also taken to be in the base given.

    ok %w[1 0 0 0], 2, [1,0,0,0]
    ok %w[  1 0 0], 2, [1,0,0]

    ok %w[  8], 10, [8]
    ok %w[1 0], 10, [1, 0]
    ok %w[  8], 16, [8]
    ok %w[1 0], 16, [1, 0]

Integers can also be negative, rather than positive. In each case
just prepend the value with a minus sign.

    check do |integer, base, digits|
      r = Radix::Integer.new(integer, base)
      r.digits.assert == digits
      r.assert.negative?
    end

    ok             -8, 2, ['-',1,0,0,0]
    ok        "-1000", 2, ['-',1,0,0,0]
    ok  %w[- 1 0 0 0], 2, ['-',1,0,0,0]

If a value has a digit outside of the range of the base an ArgumentError
will be raised.

    expect ArgumentError do
      Radix::Integer.new('9', 2)
    end

Radix adds two extension methods to more easily initialize a Radix numeric
object. `#to_radix`, on Integer and Float, writes a number's value in a
base; `#from_radix`, on String and Array, reads digits in a base. Each
simply passes the receiver on to `Radix::Integer#new`. `#b` is a short form
of both on numbers and arrays.

    check do |integer, base, digits|
      r = integer.respond_to?(:to_radix) ? integer.to_radix(base) : integer.from_radix(base)
      r.assert.is_a?(Radix::Integer)
      r.digits.assert == digits
    end

    ok 8, 2, [1,0,0,0]
    ok 4, 2, [1,0,0]

    ok "1000", 2, [1,0,0,0]
    ok  "100", 2, [1,0,0]

    ok %w"1 0 0 0", 2, [1,0,0,0]
    ok   %w"1 0 0", 2, [1,0,0]

## Conversion

Radix integers can ve converted to other bases with the #convert method.

    b = "1000".from_radix(2)
    d = b.convert(10)
    d.digits.assert == [8]

We can convert a Radix::Integer to a regular base-10 Integer with the #to_i
method.

    b = "1000".from_radix(2)
    d = b.to_i
    d.assert == 8

## Equality

Radix extend the Integer, String and Array classes with the #b method
which simplifies the creation of Radix::Integer instances. The following
return the equivalent instance of Radix::Integer.

    a = 8.b(2)
    b = "1000".from_radix(2)
    c = [1, 0, 0, 0].b(2)

    a.assert == b
    b.assert == c
    c.assert == a

    a.assert == 8
    b.assert == 8
    c.assert == 8

More stringent equality can be had from #eql?, in which the other integer
must be a Radix::Integer too.

    a.assert.eql?(b)
    a.refute.eql?(8)

## Operations

Radix::Integer supports all the usual mathematical operators.

### Addition

    check do |a, b, x|
      (a + b).assert == x
    end

    ok "1000".from_radix(2), "0010".from_radix(2), "1010".from_radix(2)
    ok "1000".from_radix(2),    "2".from_radix(8), "1010".from_radix(2)
    ok "1000".from_radix(2),    "2".from_radix(8),   "10".from_radix(10)

A more complex example.

    x = "AZ42".from_radix(62) + "54".from_radix(10)
    x.assert == "2518124".from_radix(10)
    x.assert == 2518124

Adding negative integers will, of course, be akin to subtraction.

    ok "1000".from_radix(2), "-0010".from_radix(2), "110".from_radix(2)
    ok "1000".from_radix(2),    "-2".from_radix(8), "110".from_radix(2)
    ok "1000".from_radix(2),    "-2".from_radix(8),   "6".from_radix(10)

    ok "-1000".from_radix(2), "0010".from_radix(2), "-110".from_radix(2)
    ok "-1000".from_radix(2),    "2".from_radix(8), "-110".from_radix(2)
    ok "-1000".from_radix(2),    "2".from_radix(8),   "-6".from_radix(10)

    ok "-1000".from_radix(2), "-0010".from_radix(2), "-1010".from_radix(2)
    ok "-1000".from_radix(2),    "-2".from_radix(8), "-1010".from_radix(2)
    ok "-1000".from_radix(2),    "-2".from_radix(8),   "-10".from_radix(10)

### Subtraction

    check do |a, b, x|
      (a - b).assert == x
    end

    ok "1000".from_radix(2), "10".from_radix(2), "0110".from_radix(2)
    ok "1000".from_radix(2),  "2".from_radix(8), "0110".from_radix(2)
    ok "1000".from_radix(2),  "2".from_radix(8), "6".from_radix(8)
    ok "1000".from_radix(2),  "2".from_radix(8), "6".from_radix(10)

A more complex example.

    x = "AZ42".from_radix(62) - "54".from_radix(10)
    x.assert == "2518016".from_radix(10)
    x.assert == 2518016

### Multiplication

    check do |a, b, x|
      (a * b).assert == x
    end

    ok "1000".from_radix(2), "10".from_radix(2), "10000".from_radix(2)
    ok "1000".from_radix(2),  "2".from_radix(8), "10000".from_radix(2)
    ok "1000".from_radix(2),  "2".from_radix(8), "20".from_radix(8)
    ok "1000".from_radix(2),  "2".from_radix(8), "16".from_radix(10)

A more complex example.

    x = "Z42".from_radix(62) * "4".from_radix(10)
    x.assert == "539160".from_radix(10)
    x.assert == 539160

### Division

    check do |a, b, x|
      (a / b).assert == x
    end

    ok "1000".from_radix(2), "10".from_radix(2), "100".from_radix(2)
    ok "1000".from_radix(2),  "2".from_radix(8), "100".from_radix(2)
    ok "1000".from_radix(2),  "2".from_radix(8), "4".from_radix(8)
    ok "1000".from_radix(2),  "2".from_radix(8), "4".from_radix(10)

A more complex example.

    x = "AZ42".from_radix(62) / "54".from_radix(10)
    x.assert == "46630".from_radix(10)
    x.assert == 46630

### Power

    check do |a, b, x|
      (a ** b).assert == x
    end

    ok "1000".from_radix(2), "10".from_radix(2), 64

### Modulo

    check do |a, b, x|
      (a % b).assert == x
    end

    ok "1000".from_radix(2), "10".from_radix(2), 0
    ok "1000".from_radix(2), "11".from_radix(2), 2

### Bitwise Shift

    check do |a, b, x|
      (a << b).assert == x
    end

    ok "10".from_radix(2), "10".from_radix(2), "1000".from_radix(2)
    ok "10".from_radix(2),         2, "1000".from_radix(2)
    ok "10".from_radix(2),         2, 8

### Bitwise AND

    check do |a, b, x|
      (a & b).assert == x
    end

    ok "1010".from_radix(2), "10".from_radix(2), "10".from_radix(2)
    ok "1010".from_radix(2),  "2".from_radix(8), "10".from_radix(2)

## Coerce

When a Radix::Integer is the operand in an operation against a regular
Ruby Integer, the calculation should still work via #coerce.

    check do |a, b, x|
      (a + b).assert == x
    end

    ok 10, "10".from_radix(2), "12".from_radix(10)

