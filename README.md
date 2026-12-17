# Radix

[![Gem Version](https://img.shields.io/gem/v/radix.svg?style=flat)](https://rubygems.org/gems/radix)
[![CI](https://github.com/rubyworks/radix/actions/workflows/ci.yml/badge.svg)](https://github.com/rubyworks/radix/actions/workflows/ci.yml)

<b>[Radix](https://rubyworks.github.io/radix) is a very easy to use Ruby library
for converting numbers to and from any base. It supports Integer, Float and
Rational numbers, as well as representational string-notations that need not be
in ASCII order.</b>


## Features

* Convert to and from any base.
* Convert Integer, Float and Rational numbers.
* Define custom encodings and character sets.
* Encode strings of bytes in any base, and decode them again.
* Very intuitive API.


## Usage

Base conversions with ASCII ordered notations are easy in Ruby.

```ruby
255.to_s(16)   #=> "ff"

"FF".to_i(16)  #=> 255
```

But Ruby reaches its limit at base 36.

```ruby
255.to_s(37)   #=> ArgumentError
```

Radix provides the means of converting to and from any base. It goes two
ways: `#to_radix`, on Integer and Float, takes a number's value and writes it
in a base, and `#from_radix`, on String and Array, takes digits and reads them
in a base. Either way the result is a Radix number, which can be converted to
other bases and used in arithmetic.

```ruby
255.to_radix(16).to_a      #=> [15, 15]
"10".from_radix(16).to_i   #=> 16
```

For example, a number in base 256 can be represented by the array `[100, 10]`
(`100*256 + 10`) and can be converted to base 10.

```ruby
[100,10].from_radix(256).to_a(10)  #=> [2,5,6,1,0]
```

Or, to get a string representation for any base.

```ruby
[100,10].from_radix(256).to_s(10)  #=> "25610"
```

A string representation of a number can be converted too.

```ruby
"10".from_radix(62).to_s(10)  #=> "62"
```

To use a custom character set, use an array of characters as the base
rather than an integer. For example we can convert a base 10 number
to another base 10 number using a different encoding.

```ruby
base = [:Q, :W, :E, :R, :T, :Y, :U, :I, :O, :P]

"10".from_radix(10).to_a(base)  #=> [:W, :Q]
```

### Converting between sets of digits, and encoding bytes

`Radix::Base` is a base's set of digits. `Radix.convert` reads a number in
one base and writes it in another, string to string, in a single step.
Give a number from 2 to 62 for Radix's own digits, or a `Radix::Base` for
digits of your own.

```ruby
Radix.convert("FF", 16, 10)  #=> "255"

b65 = Radix::Base.new(Radix::BASE::B62 + %w[- _ ~])
Radix.convert("123456789012345", 10, b65)  #=> "PBzdac4Z"
```

A `Radix::Base` can also encode a string of bytes in its base, and decode
it again. Leading zero bytes are kept, as in Base58.

```ruby
b62 = Radix::Base.new(62)
b62.encode("hello")               #=> "7tQLFHz"
b62.decode(b62.encode("\x00hi"))  #=> "\x00hi"
```

The number classes take a `Radix::Base` wherever they take an array of
characters, as in `255.to_radix(b62)`.

To learn more have a look at the [demos](demo/), which are also Radix's
tests.

### The short form `#b`, and Ruby's own `String#b`

`#b` is a short form of `#to_radix` on Integer and Float, and of
`#from_radix` on Array: `255.b(16)`, `[1, 0].b(16)`.

On String, `#b` with a base is deprecated, and will be removed in Radix 3.0:
Ruby has a `String#b` of its own, which returns a copy of a string in
ASCII-8BIT encoding. Use `String#from_radix` instead. Called without a base,
`String#b` is Ruby's method. If you would rather not use the core extensions,
the classes can be used directly:

```ruby
Radix::Integer.new("10", 62).to_s(10)  #=> "62"
```


## Installing

Radix needs Ruby 2.7 or later. With Bundler, add it to your project's Gemfile:

    gem 'radix'

Or install it with RubyGems:

    $ gem install radix


## Special Thanks

Special thanks to **douglascodes** for taking the time to fully document
Radix's API. Documentation is an under-addressed and time-consuming affair,
so your contribution is greatly appreciated. Thank you, Douglas!


## Copyrights

Copyright (c) 2009 [Rubyworks](https://rubyworks.github.io)

This program is distributable in accordance with the *BSD-2-Clause* license.

See LICENSE.txt for details.

