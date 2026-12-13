# Ruby's String#b (Issue #10)

Since version 2.0, Ruby has had a `String#b` method of its own, which returns
a copy of the string in ASCII-8BIT encoding. Radix used the same name, with a
base, to make a Radix number from a string. That form is deprecated: use
`String#from_radix`, which reads the string's digits in the given base.

    "10".from_radix(62).to_i  #=> 62

`String#b` with a base still works, but warns, naming `from_radix`.

    require 'stringio'

    stderr, $stderr = $stderr, StringIO.new
    begin
      number = "10".b(62)
      warning = $stderr.string
    ensure
      $stderr = stderr
    end

    number.to_i  #=> 62
    warning.assert =~ /String#b with a base is deprecated/
    warning.assert =~ /from_radix/

Called without a base, it is Ruby's method, and doesn't warn.

    string = "héllo"
    binary = string.b

    binary.encoding     #=> Encoding::ASCII_8BIT
    binary.bytes        #=> string.bytes
    binary.equal?(string).assert == false
    string.encoding     #=> Encoding::UTF_8

Ruby's method is also available as `String#ascii`.

    "héllo".ascii.encoding  #=> Encoding::ASCII_8BIT

Integers, floats and arrays have no `#b` of Ruby's to clash with, so there
`#b` stays, as a short form of `#to_radix` and `#from_radix`.

    10.b(16).to_a         #=> [10]
    [1, 0].b(16).to_i     #=> 16
