defmodule HyftarAoc.Helpers.Tuple do
  def to_string(tuple) do
    tuple
    |> Tuple.to_list()
    |> Enum.join(", ")
    |> then(&"{#{&1}}")
  end
end
