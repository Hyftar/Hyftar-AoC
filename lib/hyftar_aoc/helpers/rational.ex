defmodule HyftarAoc.Helpers.Rational do
  @moduledoc """
  Exact rational numbers as `{numerator, denominator}`, always normalized
  (reduced, with a positive denominator).
  """

  @type t :: {integer(), pos_integer()}

  def new(numerator, denominator \\ 1)
  def new(_numerator, 0), do: raise(ArithmeticError)

  def new(numerator, denominator) do
    gcd = Integer.gcd(numerator, denominator)
    sign = if denominator < 0, do: -1, else: 1
    {sign * Kernel.div(numerator, gcd), sign * Kernel.div(denominator, gcd)}
  end

  def add({a, b}, {c, d}), do: new(a * d + c * b, b * d)
  def neg({a, b}), do: {-a, b}
  def sub(x, y), do: add(x, neg(y))
  def mul({a, b}, {c, d}), do: new(a * c, b * d)
  def divide({a, b}, {c, d}), do: new(a * d, b * c)

  def zero?({n, _d}), do: n == 0
  def integer?({_n, d}), do: d == 1
end
