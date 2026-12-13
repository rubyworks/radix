# To and from a radix (Issue #13)

`10.b(16)` and `"10".b(16)` are different numbers, because `#b` goes in
opposite directions. On a number, it takes the number's value and writes
it in the base; on a string, it takes the digits and reads them in the
base. The two directions have their own names: `#to_radix` on Integer and
Float, and `#from_radix` on String and Array.

    10.to_radix(16).to_i        #=> 10
    10.to_radix(16).to_a        #=> [10]

    "10".from_radix(16).to_i    #=> 16
    "10".from_radix(16).to_a    #=> [1, 0]

    [1, 0].from_radix(16).to_i  #=> 16

Either way the result is a Radix number in base 16.

    10.to_radix(16).base        #=> 16
    "10".from_radix(16).base    #=> 16

Floats go both ways too.

    0.5.to_radix(2).to_s        #=> "0.1"
    "0.1".from_radix(2).to_f    #=> 0.5
