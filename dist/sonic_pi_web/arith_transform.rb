# ============================================================
# Figurate Numbers v1.7.0 - Sonic Pi Web
# Generated from: https://github.com/edelveart/figurate_numbers
# Author: Edgar Delgado Vega
# Bundle: arith_transform
# Generated automatically - DO NOT EDIT
# ============================================================


# ============================================================
# BEGIN: utils/utils.rb
# ============================================================

module FigurateNumbers
  # Module containing utility methods for working with figurate number sequences.
  module Utils
    module_function

    def factorial_iter(num)
      t = 1
      (1..num).each do |i|
        t *= i
      end
      t
    end

    def binomial_coefficient(n, k)
      factorial_iter(n) / (factorial_iter(k) * factorial_iter(n - k))
    end

    def rising_factorial(n, k)
      t = 1
      (n..(n + k - 1)).each do |i|
        t *= i
      end
      t
    end

    def pseudo_rising_factorial(n, k)
      t = 1
      (n..(n + k - 2)).each do |i|
        t *= i
      end
      t
    end

    def pseudo_pochhammer_function(n, k)
      (n..(n + k - 2)).reduce(:*)
    end

    def _validation_fnomial(n, k)
      raise ArgumentError, 'n must be a non-negative Integer' unless n.is_a?(Integer) && n >= 0
      raise ArgumentError, 'k must be an Integer between 0 and n' unless k.is_a?(Integer) && k.between?(0, n)
    end

    def _calculate_fnomial(first, last, k)
      numerator = 1
      denominator = 1

      k.times do |i|
        numerator *= last[i]
        denominator *= first[i]

        gcd = numerator.gcd(denominator)
        numerator /= gcd
        denominator /= gcd
      end

      [numerator, denominator]
    end

    def figurate_binomial(n, k, seq)
      _validation_fnomial(n, k)

      k = [k, n - k].min
      first = []
      last = []
      (1..n).each do |i|
        value = seq.next
        first << value if i <= k
        last << value if i > n - k
      end
      numerator, denominator = _calculate_fnomial(first, last, k)

      denominator == 1 ? numerator : Rational(numerator, denominator)
    end
  end
end

# ============================================================
# END: utils/utils.rb
# ============================================================

# ============================================================
# BEGIN: utils/modn_utils.rb
# ============================================================

module FigurateNumbers
  # Provides modular arithmetic methods (mod n) for transforming figurate number sequences.
  module ModNUtils
    extend self

    def n_power(n, power)
      n.pow(power)
    end

    def mod_reduc(n, mod)
      n % mod
    end

    def q_residues(n, power, mod)
      mod_reduc(n_power(n, power), mod)
    end

    def inversion(n, mod)
      inv = n * -1
      mod_reduc(inv, mod)
    end
  end
end

# ============================================================
# END: utils/modn_utils.rb
# ============================================================

# ============================================================
# BEGIN: utils/padic_utils.rb
# ============================================================

module FigurateNumbers
  # Module providing p-adic methods for transforming
  # sequences of figurate numbers.
  module PAdicUtils
    extend self
    def prime?(n)
      return false if n < 2
      return true if n == 2
      return false if n.even?

      divisor = 3

      while divisor * divisor <= n
        return false if (n % divisor).zero?

        divisor += 2
      end

      true
    end

    def first_n_primes(n)
      return [] if n <= 0
      return [2] if n == 1

      primes = [2]
      candidate = 3

      while primes.length < n
        primes << candidate if prime?(candidate)
        candidate += 2
      end

      primes
    end

    def padic_valuation(base_ten_number, p)
      raise "#{p} is not a prime number" unless prime?(p)

      index = 0
      return index if base_ten_number < 1

      while base_ten_number % (p**index) == 0 # rubocop:disable Style/NumericPredicate,Style/WhileUntilModifier
        index += 1
      end
      index - 1
    end

    def padic_norm(base_ten_number, p)
      return 0 if base_ten_number == 0 # rubocop:disable Style/NumericPredicate

      power = padic_valuation(base_ten_number, p)
      Rational(1, p**power)
    end

    def padic_expansion(base_ten_number, p, precision = 10, reverse_trim = false) # rubocop:disable Style/OptionalBooleanParameter,Metrics/AbcSize,Metrics/MethodLength
      inverse_limit_arr = []
      (1..precision).each do |index|
        power = p**index
        inverse_limits = ((base_ten_number % power) + power) % power
        inverse_limit_arr << inverse_limits
      end
      p_adic_expansion_array = [inverse_limit_arr[0]]

      (0...(precision - 1)).each do |index|
        a1 = inverse_limit_arr[index + 1]
        a0 = inverse_limit_arr[index]
        power = p**(index + 1)
        digits = (a1 - a0) / power
        p_adic_expansion_array << digits
      end

      if reverse_trim
        reversed = p_adic_expansion_array.reverse
        first_nonzero_index = reversed.index { |digit| digit != 0 } || 0
        reversed[first_nonzero_index..-1]
      else
        p_adic_expansion_array
      end
    end

    def morita_gamma(n, p)
      raise ArgumentError, 'n must be >= 1' if n < 1
      raise ArgumentError, 'p must be prime' unless prime?(p)

      product = 1
      (1...n).each do |j|
        product *= j if j % p != 0
      end

      sign = n.even? ? 1 : -1
      sign * product
    end
  end
end

# ============================================================
# END: utils/padic_utils.rb
# ============================================================

# ============================================================
# BEGIN: arith_transform.rb
# ============================================================




module FigurateNumbers
  # Provides arithmetic methods for transforming and analyzing figurate number sequences.
  module ArithTransform
    extend self

    def n_residue(n, pow, mod)
      ModNUtils.q_residues(n, pow, mod)
    end

    def pc_inversion(n, mod)
      ModNUtils.inversion(n, mod)
    end

    def first_prime_numbers(n)
      PAdicUtils.first_n_primes(n)
    end

    def padic_val(n, p)
      PAdicUtils.padic_valuation(n, p)
    end

    def ring_padic_val(seq, p)
      seq.map do |delta|
        PAdicUtils.padic_valuation(delta, p)
      end
    end

    def padic_norm(n, p)
      PAdicUtils.padic_norm(n, p)
    end

    def ring_padic_norm(seq, p)
      seq.map do |delta|
        PAdicUtils.padic_norm(delta, p)
      end
    end

    def padic_expansion(n, p, precision = 10, reverse: false)
      PAdicUtils.padic_expansion(n, p, precision, reverse)
    end

    def ring_padic_expansion(seq, p, precision = 10, reverse: false)
      seq.map do |delta|
        PAdicUtils.padic_expansion(delta, p, precision, reverse)
      end
    end

    def figuratenomial(n, k, seq)
      Utils.figurate_binomial(n, k, seq)
    end

    def morita_gamma(n, p)
      PAdicUtils.morita_gamma(n, p)
    end
  end
end

# ============================================================
# END: arith_transform.rb
# ============================================================

# ============================================================
# FigurateNumbers public API
# ============================================================

module FigurateNumbers
  extend ArithTransform
end

ArithTransform = FigurateNumbers::ArithTransform
