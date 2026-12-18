require_relative 'utils/padic_utils'
require_relative 'utils/modn_utils'
require_relative 'utils/utils'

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
