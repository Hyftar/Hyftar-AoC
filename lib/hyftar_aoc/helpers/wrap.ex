defmodule HyftarAoc.Helpers.Wrap do
  def unwrap({symbol, result}, symbol), do: result
  def wrap(input, symbol), do: {symbol, input}
end
