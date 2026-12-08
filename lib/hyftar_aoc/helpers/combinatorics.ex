defmodule HyftarAoc.Helpers.Combinatorics do
  @doc "Every `{a, b}` combination of the two enumerables."
  def cartesian_product(as, bs), do: Enum.flat_map(as, fn a -> Enum.map(bs, &{a, &1}) end)
end
