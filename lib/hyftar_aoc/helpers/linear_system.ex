defmodule HyftarAoc.Helpers.LinearSystem do
  @moduledoc """
  Solves systems of linear equations with Gauss-Jordan elimination over exact
  rationals.

  An equation is `{%{var => coefficient}, constant}`, meaning
  `sum(coefficient * var) = constant`. Coefficients and constants are
  integers. Equations that reduce to `0 = c` (duplicates, or inconsistent
  ones) are ignored.
  """

  alias HyftarAoc.Helpers.Rational

  @doc """
  Returns `%{var => Rational.t()}` for every variable whose value is uniquely
  determined by the system. Underdetermined variables are left out.
  """
  def solve(equations) do
    equations
    |> reduce()
    |> Enum.filter(fn {_var, {others, _const}} -> map_size(others) == 0 end)
    |> Map.new(fn {var, {_others, const}} -> {var, const} end)
  end

  @doc """
  Reduces the system to reduced row echelon form, as
  `%{pivot_var => {other_coefficients, constant}}` meaning
  `pivot_var + sum(other_coefficient * other_var) = constant`.
  """
  def reduce(equations) do
    equations
    |> Enum.map(&to_rational/1)
    |> Enum.reduce(%{}, &add_equation/2)
  end

  defp to_rational({coeffs, const}) do
    coeffs
    |> Map.new(fn {var, coef} -> {var, Rational.new(coef)} end)
    |> drop_zeroes()
    |> then(&{&1, Rational.new(const)})
  end

  defp add_equation({coeffs, const}, pivots) do
    {coeffs, const} =
      Enum.reduce(coeffs, {coeffs, const}, fn {var, _}, row ->
        case Map.fetch(pivots, var) do
          {:ok, pivot_row} -> eliminate(row, var, pivot_row)
          :error -> row
        end
      end)

    case Enum.at(coeffs, 0) do
      nil ->
        pivots

      {var, coef} ->
        pivot_row =
          {coeffs
           |> Map.delete(var)
           |> Map.new(fn {k, v} -> {k, Rational.divide(v, coef)} end),
           Rational.divide(const, coef)}

        pivots
        |> Map.new(fn {pivot, {others, _} = row} ->
          if Map.has_key?(others, var),
            do: {pivot, eliminate(row, var, pivot_row)},
            else: {pivot, row}
        end)
        |> Map.put(var, pivot_row)
    end
  end

  # Subtracts `factor * pivot_row` from `row`, where factor is the
  # coefficient of `var` in `row`, removing `var` from it.
  defp eliminate({coeffs, const}, var, {others, pivot_const}) do
    factor = Map.fetch!(coeffs, var)

    coeffs =
      Enum.reduce(others, Map.delete(coeffs, var), fn {k, v}, acc ->
        Map.update(
          acc,
          k,
          Rational.neg(Rational.mul(factor, v)),
          &Rational.sub(&1, Rational.mul(factor, v))
        )
      end)

    {drop_zeroes(coeffs), Rational.sub(const, Rational.mul(factor, pivot_const))}
  end

  defp drop_zeroes(coeffs),
    do: coeffs |> Enum.reject(fn {_, v} -> Rational.zero?(v) end) |> Map.new()
end
