# Radix::Base

A Radix::Base is a base's set of digits. With one, a number written in
one set of digits can be converted into another in a single step, and
strings of bytes can be encoded in a base and decoded again.

    require 'radix/base'

## Base Instance

First let's try something we all know, converting decimal to hexadecimal.
To do this we set up the radix base objects for each base.

    b10 = Radix::Base.new(Radix::BASE::B10)
    b16 = Radix::Base.new(Radix::BASE::B16)

Now we can convert from one base to the other.

    b16.convert("16" , b10).should == "10"
    b16.convert("160", b10).should == "A0"
    b16.convert("255", b10).should == "FF"

To confirm, let's convert from hexadecimal back to decimal.

    b10.convert("10", b16).should == "16"
    b10.convert("A0", b16).should == "160"
    b10.convert("FF", b16).should == "255"

If we are happy with standard encodings then we can simply provide an
integer base, rather than a Radix::Base object.

    b10.convert("10", 16).should == "16"
    b10.convert("A0", 16).should == "160"
    b10.convert("FF", 16).should == "255"

Now let's try a more down to earth base, my favorite,
senary, or base six.

    b6  = Radix::Base.new(0..5)
    b6.convert("39", 10).should == "103"

And the notations need not be in ASCII order. Odd alternate notations
can be used as well.

    qwerty = Radix::Base.new([:Q, :W, :E, :R, :T, :Y, :U, :I, :O, :P])
    qwerty.convert("FF", 16).should == "EYY"

## Encoding and Decoding

Radix::Base instances can also be used to encode and decode strings.

    b16.encode("CHARLIE").should == "434841524C4945"
    b16.decode("434841524C4945").should == "CHARLIE"

Encoding treats the bytes as one big number. A zero byte at the front
adds nothing to that number, so each one becomes a zero digit at the
front instead, as in Base58. That way decoding gives back exactly the
bytes that were encoded.

    b62 = Radix::Base.new(62)

    b62.encode("\x00\x00hi").should == "006x7"
    b62.decode("006x7").should == "\x00\x00hi"

    b62.encode("").should == ""
    b62.decode("").should == ""

Decoding returns the bytes as a binary (ASCII-8BIT) string. If they are
text, say how it is encoded.

    text = b62.decode(b62.encode("héllo"))
    text.encoding.should == Encoding::BINARY
    text.force_encoding("UTF-8").should == "héllo"

## Mistakes

A character that isn't a digit of the base raises a TypeError naming it.
Radix's own digits are upper case before lower case, so lower case
hexadecimal needs its own base.

    error = (Radix.convert("ff", 16, 10) rescue $!)
    error.class.should == TypeError
    error.message.should == '"f" is not a digit in base 16 (0123456789ABCDEF)'

    hex = Radix::Base.new(Radix::BASE::HEX)
    b10.convert("ff", hex).should == "255"

Numbered bases go from 2 to 62, as far as Radix's own digits go. Beyond
that, give the characters.

    expect ArgumentError do
      Radix::Base.new(64)
    end

    expect ArgumentError do
      Radix::Base.new(1)
    end

Each character of a base must be different, or reading a number back
would be ambiguous.

    expect ArgumentError do
      Radix::Base.new([:Q, :W, :E, :R, :T, :Y, :U, :I, :O, :U])
    end

## Module Methods

For further convenience, Radix provides functions to convert to and from
standard notations up to 62 without creating an instance of Radix::Base.

    Radix.convert("10", 16, 10).should == "16"
    Radix.convert("A0", 16, 10).should == "160"
    Radix.convert("FF", 16, 10).should == "255"

Let's try that again with the largest numbered base.

    Radix.convert(     "62", 10, 62).should == "10"
    Radix.convert("8814542", 10, 62).should == "az42"

    Radix.convert(     "10", 62, 10).should == "62"
    Radix.convert(   "az42", 62, 10).should == "8814542"

A base with characters of its own can be larger. Here is base 65,
Radix's 62 digits and three more.

    b65 = Radix::Base.new(Radix::BASE::B62 + ['-', '_', '~'])

    Radix.convert("123456789012345", 10, b65).should == "PBzdac4Z"
    Radix.convert("PBzdac4Z", b65, 10).should == "123456789012345"

Finally, we will demonstrate how to convert bases larger than 62
without characters at all. These can only be represented as arrays
of digit values.

    Radix.convert_base([100, 10], 256, 10).should == [2, 5, 6, 1, 0]
    Radix.convert_base([2, 5, 6, 1, 0], 10, 256).should == [100, 10]
    Radix.convert_base([1, 0, 1, 0, 1], 2, 10).should == [2, 1]

## With the Number Classes

Radix::Integer, Radix::Float and Radix::Rational take a Radix::Base
wherever they take an array of characters.

    255.to_radix(qwerty).to_s.should == "EYY"
    "EYY".from_radix(qwerty).to_i.should == 255
    255.to_radix(16).to_s(qwerty).should == "EYY"

The number classes read "-", "." and "/" as a minus sign, a point and a
fraction bar, so they can't read a base that uses those as digits. Base
65 above is one. Convert such numbers with Radix::Base itself.

    "-".from_radix(b65).to_i.should_not == 62
    Radix.convert("-", b65, 10).should == "62"
