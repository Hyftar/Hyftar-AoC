defmodule HyftarAoc.Solutions.Y26.Day11 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> Enum.map(fn
      line ->
        Regex.named_captures(
          ~r/^(?<operation>acc = (?<a>acc|-?\d+) (?<operator>[+-]) (?<b>acc|-?\d+))(?<condition>.+acc (?<comparison>[><]) (?<cond_value>-?\d+))?$/,
          line
        )
    end)
    |> Enum.map(fn
      %{"cond_value" => cond_value, "a" => a, "b" => b} = line ->
        line
        |> maybe_parse_int("cond_value", cond_value)
        |> maybe_parse_int("a", a)
        |> maybe_parse_int("b", b)
    end)
  end

  def maybe_parse_int(map, key, value) do
    case Integer.parse(value) do
      {int, ""} -> Map.put(map, key, int)
      _ -> map
    end
  end

  def part_one(problem) do
    problem
    |> Enum.reduce(
      2026,
      fn
        %{"condition" => "", "operation" => op}, acc ->
          eval(op, acc)

        %{"condition" => cond, "operation" => op}, acc ->
          cond
          |> String.slice(4..-1//1)
          |> Code.eval_string(acc: acc)
          |> then(fn
            {true, _} -> eval(op, acc)
            _ -> acc
          end)
      end
    )
  end

  def part_two(problem) do
    problem
    |> Enum.reduce([{starting_range(problem), 1}], fn line, pieces ->
      pieces
      |> Enum.flat_map(fn {range, count} ->
        maybe_split(range, line)
        |> Enum.map(fn new_range -> {new_range, count} end)
      end)
      |> merge()
    end)
    |> count_at(2026)
  end

  def starting_range(problem) do
    reach = 2026 + Enum.sum_by(problem, &abs(constant(&1)))
    {-reach, reach}
  end

  def constant(%{"a" => "acc", "b" => n}), do: n
  def constant(%{"a" => n}), do: n

  def maybe_split(range, line) do
    {matching, other} = split(range, line)
    Enum.map(matching, &transform(&1, line)) ++ other
  end

  def split(range, %{"condition" => ""}), do: {[range], []}

  def split({min, max}, %{"comparison" => "<", "cond_value" => c}),
    do: {non_empty(min, min(max, c - 1)), non_empty(max(min, c), max)}

  def split({min, max}, %{"comparison" => ">", "cond_value" => c}),
    do: {non_empty(max(min, c + 1), max), non_empty(min, min(max, c))}

  def non_empty(min, max) when min <= max, do: [{min, max}]
  def non_empty(_, _), do: []

  def transform({min, max}, line), do: Enum.min_max([run(min, line), run(max, line)])

  def run(acc, %{"a" => a, "operator" => "+", "b" => b}), do: value(a, acc) + value(b, acc)
  def run(acc, %{"a" => a, "operator" => "-", "b" => b}), do: value(a, acc) - value(b, acc)

  def value("acc", acc), do: acc
  def value(n, _acc), do: n

  def merge(pieces) do
    pieces
    |> Enum.flat_map(fn {{min, max}, _} -> [min, max + 1] end)
    |> Enum.uniq()
    |> Enum.sort()
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [min, next] -> {{min, next - 1}, count_at(pieces, min)} end)
    |> Enum.reject(fn {_, count} -> count == 0 end)
  end

  def count_at(pieces, x) do
    pieces
    |> Enum.filter(fn {{min, max}, _} -> min <= x and x <= max end)
    |> Enum.sum_by(fn {_, count} -> count end)
  end

  def eval(code, acc_value) do
    Code.eval_string(code, acc: acc_value)
    |> then(fn {_, [acc: acc]} -> acc end)
  end
end
