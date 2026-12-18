# RELEASE HISTORY

## 2.5.0 / 2026-12-18

This release brings `Radix::Base` up to date rather than deprecating it
(issue #3). It is the way to convert a number between two sets of digits
in one step, and to encode bytes in a base. Most importantly, encoding no
longer loses leading zero bytes.

Changes:

* Fix `Radix::Base#encode` and `#decode`, which dropped leading zero bytes,
  so that `"\x00hi"` came back as `"hi"`, and turned `""` into `"\x00"`.
  Each leading zero byte now becomes a leading zero digit, as in Base58.
  Strings without one encode as before; decoding a string that starts
  with zero digits now gives a zero byte for each.
* `Radix::Base.new` raises ArgumentError for a numbered base outside 2 to
  62 (64 used to give base 62 without a word, and 1 to hang a conversion),
  and for a set of digits with a character repeated.
* A character that isn't a digit of the base raises TypeError with a
  message naming it, as it used to raise TypeError with none.
* `Radix.convert_base` raises ArgumentError for a base below 2.
* Radix::Integer, Radix::Float and Radix::Rational accept a `Radix::Base`
  wherever they take an array of characters.
* `Radix::Base#convert_base` calls `Radix.convert_base` rather than
  repeating it.


## 2.4.0 / 2026-12-13

This release gives each direction of `#b` its own name, `#to_radix` for
numbers and `#from_radix` for digits, and so settles the clash with Ruby's
own `String#b`.

Changes:

* Add `Integer#to_radix` and `Float#to_radix`, which take a number's value
  and write it in a base, and `String#from_radix` and `Array#from_radix`,
  which take digits and read them in a base. `#b` did both, which is why
  `10.b(16)` (ten) and `"10".b(16)` (sixteen) differ (issue #13); the new
  names say which way each goes.
* Deprecate `String#b` with a base, which clashes with Ruby's own
  `String#b` (issue #10). It warns, naming `String#from_radix`, and will
  be removed in Radix 3.0. Without a base it is Ruby's method, as before.
  On Integer, Float and Array, `#b` stays as a short form.


## 2.3.0 / 2026-12-13

Radix's first changes since 2015 are housekeeping: the library does what it
did, on the Rubies in use today.

Changes:

* Require Ruby 2.7 or later, and test on Ruby 2.7 to 4.0.
* Remove `Radix.metadata` and the constants it supplied, other than
  `Radix::VERSION`, which is now an ordinary constant.
* Remove the `Float#to_r` that was defined for Ruby 1.8.
* Fix the README's custom character set example, which used the same
  character twice. (Javier Cejudo)
* Correct the README on string output for bases above 62. (Jakukyo Friel)
* Fix the README's arithmetic for `[100, 10]` in base 256, which is
  `100*256 + 10`.
* Document and test that `String#b` without a base is Ruby's own method.
* Replace the Indexer, Assembly and Travis CI files with a standard gemspec,
  a Rakefile and GitHub Actions.


## 2.2.1 / 2015-03-02

This release fixes a couple of issues. One unsettling issue in particular,
somewhere around Ruby 2.0, `String#b` became an offical core method
that force-encodes a string to ASCII 8-bit. This, of course, broke Radix :(
That aside, it seems like a rather weak name for such a method. `String#ascii`
seems a much better choice (IOHO). Thankfully, there's just enough wiggle-room
to implement a work around, so the Radix API remains the same. In addition,
there was a bug when trying to decode custom character sets, which has been
fixed.

Changes:

* Work around Ruby's `String#b` method.
* Fix custom base decoding.


## 2.2.0 / 2013-03-20

Good documentation is so under-addressed by most developers that we really
have to roll out the bright lights when someone comes along and takes 
up the time consuming mantle of documenting an API in complete detail.
This is exactly what happened with Radix this last month. A coder going
by the unassuming handle, **douglascodes**, announced his desire to 
document Radix and proceeded to do so until YARD pronounced 100%
completeness. Hey, we think that is worth of a whole version bump and 
a big shout-out for Douglas!

Changes:

* 100% API documentation coverage. (douglascodes)


## 2.1.1 / 2013-02-06

Minor release to fix gemspec. Which, alas, Bundler cannot do without.

Changes:

* Update .gemspec file for latest indexer.


## 2.1.0 / 2013-01-31

This release fixes two bugs. The first caused base conversions of `0`
to return an empty string. Second, the `Float#to_r` extension was
 using multiplication when it should have been using power. 
Ruby 1.9 includes `Float#to_r` though, so the use of Radix's *fixed*
core extension is conditioned on Ruby 1.8 now. This release also 
updates  the build a bit, primarily converting RDoc documents to 
Markdown.

Changes:

* Fix issue #5, Float#to_r using times instead of power. (simonratner)
* Fix issue #4, zero converts to empty string. (bbasata)
* Convert RDoc documents to Markdown.


## 2.0.1 / 2011-10-23

This release is simply an administrative release to update the project
build configuration. The functionality of the library itself has not
changed. This release also transitions the project to the BSD-2-Clause
license.

Changes:

* Modernize build configuration.
* Switch to BSD-2-Clause license.


## 2.0.0 / 2010-10-31

Radix::Number has been deprecate in favor of three separate classes,
Radix::Integer, Radix::Float and Radix::Rational. In addition
implementation of these classes has been reworked.

Changes:

* Deprecate Radix::Number
* Add Radix::Integer
* Add Radix::Float
* Add Radix::Rational


## 1.1.0 / 2010-09-03

Radix now provides an actual Numeric subclass, Radix::Number, that stores
the base and can be used like any other Numeric object. This makes it very
easy to convert and manipulate numbers in any base. The implementation is still
a bit nascent. For the moment, it only supports the most basic math operators
and only handles integer values, but future releases will continue to expand
on it's capabilities.

Changes:

* Add Radix::Number to handle bases like any other numeric.
* Rename Radix class to Radix::Base.


## 1.0.0 / 2009-07-01

This is the initial stand-alone release of Radix,
ported from the basex.rb library of Ruby Facets.

Changes:

* Happy Birthday!

