defmodule HyftarAoc.Solutions.Y26.Day07 do
  alias AoC.Input
  alias HyftarAoc.Helpers.{LinearSystem, Rational}
  import HyftarAoc.Helpers.Combinatorics, only: [cartesian_product: 2]

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      Regex.named_captures(
        ~r/
            ^
              (?<code>\w+)
              \s
              (?:
                (?<exact>is\sat\s(?<exact_x>\d+),(?<exact_y>\d+))|
                (?<offset>is\s(?<offset_x>[+\-]\d+),(?<offset_y>[+\-]\d+)\sfrom\s(?<offset_code>\w+))|
                (?<between>is\sbetween\s(?<between_a>\w+)\sand\s(?<between_b>\w+))
              )
            $
          /x,
        line
      )
      |> build_location()
    end)
    |> Enum.reduce(%{}, &add_rule(&2, &1))
  end

  def part_one(problem) do
    problem
    |> recurse_solve("SHOVEL")
    |> Map.fetch!("SHOVEL")
    |> then(fn %{x: x, y: y} -> "#{x},#{y}" end)
  end

  def part_two(problem) do
    problem
    |> recurse_solve("X")
    |> Map.fetch!("X")
    |> then(fn %{x: x, y: y} -> "#{x},#{y}" end)
  end

  def recurse_solve(map, target) do
    map
    |> add_reverse_rules()
    |> do_recurse_solve(target)
  end

  defp do_recurse_solve(map, target) do
    if solved?(Map.get(map, target)) do
      map
    else
      map
      |> Map.keys()
      |> Enum.reduce({map, false}, fn code, {acc, progressed?} ->
        location = Map.fetch!(acc, code)

        case narrow(acc, location) do
          ^location -> {acc, progressed?}
          narrowed -> {Map.put(acc, code, narrowed), true}
        end
      end)
      |> then(fn {next_map, progressed?} ->
        if progressed? do
          do_recurse_solve(next_map, target)
        else
          case linear_solve(next_map) do
            ^next_map -> raise "Unable to solve #{target}"
            solved_map -> do_recurse_solve(solved_map, target)
          end
        end
      end)
    end
  end

  def linear_solve(map) do
    xs = solve_axis(map, :x)
    ys = solve_axis(map, :y)

    xs
    |> Enum.filter(fn {code, _x} -> Map.has_key?(ys, code) end)
    |> Enum.reduce(map, fn {code, x}, acc ->
      location =
        Map.get(acc, code, %{code: code, x: nil, y: nil, candidates: nil, rules: []})

      candidates =
        case location.candidates do
          nil ->
            {MapSet.new([x]), MapSet.new([ys[code]])}

          {cxs, cys} ->
            {MapSet.intersection(cxs, MapSet.new([x])),
             MapSet.intersection(cys, MapSet.new([ys[code]]))}
        end

      Map.put(acc, code, %{location | candidates: candidates})
    end)
  end

  defp solve_axis(map, axis) do
    map
    |> Enum.flat_map(fn {code, location} ->
      Enum.flat_map(location.rules, &equation(map, code, &1, axis))
    end)
    |> LinearSystem.solve()
    |> Enum.filter(fn {_code, value} -> Rational.integer?(value) end)
    |> Map.new(fn {code, {value, 1}} -> {code, value} end)
  end

  defp equation(map, code, %{type: :exact} = rule, axis),
    do: build_equation(map, axis, [{code, 1}], Map.fetch!(rule, axis))

  defp equation(map, code, %{type: :offset, offset_code: other} = rule, axis) do
    offset = if axis == :x, do: rule.offset_x, else: rule.offset_y
    build_equation(map, axis, [{code, 1}, {other, -1}], offset)
  end

  defp equation(map, code, %{type: :between, a: a, b: b}, axis),
    do: build_equation(map, axis, [{code, 2}, {a, -1}, {b, -1}], 0)

  defp equation(_map, _code, %{type: :reverse_between}, _axis), do: []

  # Solved locations become constants, everything else is a variable.
  defp build_equation(map, axis, terms, constant) do
    Enum.reduce(terms, {%{}, constant}, fn {code, coef}, {coeffs, const} ->
      location = Map.get(map, code)

      if solved?(location),
        do: {coeffs, const - coef * Map.fetch!(location, axis)},
        else: {Map.update(coeffs, code, coef, &(&1 + coef)), const}
    end)
    |> List.wrap()
  end

  defp narrow(_map, %{x: x, y: y} = location) when not is_nil(x) and not is_nil(y),
    do: location

  defp narrow(map, location) do
    sets =
      location.rules
      |> Enum.filter(&can_solve?(map, &1))
      |> Enum.map(fn rule ->
        {xs, ys} = solve(map, rule)
        {MapSet.new(xs), MapSet.new(ys)}
      end)

    case Enum.reject([location.candidates | sets], &is_nil/1) do
      [] ->
        location

      [first | rest] ->
        {xs, ys} =
          Enum.reduce(rest, first, fn {xs, ys}, {acc_xs, acc_ys} ->
            {MapSet.intersection(xs, acc_xs), MapSet.intersection(ys, acc_ys)}
          end)

        case {MapSet.to_list(xs), MapSet.to_list(ys)} do
          {[], _} -> raise "Conflicting rules for #{location.code}"
          {_, []} -> raise "Conflicting rules for #{location.code}"
          {[x], [y]} -> %{location | x: x, y: y, candidates: {xs, ys}}
          _ -> %{location | candidates: {xs, ys}}
        end
    end
  end

  def add_reverse_rules(map) do
    map
    |> Map.values()
    |> Enum.flat_map(& &1.rules)
    |> Enum.flat_map(&reverse_rules/1)
    |> Enum.reduce(map, &add_rule(&2, &1))
  end

  defp reverse_rules(%{type: :offset, code: code, offset_code: other, offset_x: dx, offset_y: dy}) do
    [
      %{
        code: other,
        type: :offset,
        offset_x: -dx,
        offset_y: -dy,
        offset_code: code
      }
    ]
  end

  defp reverse_rules(%{type: :between, code: code, a: a, b: b}) do
    [
      %{code: a, type: :reverse_between, middle: code, other: b},
      %{code: b, type: :reverse_between, middle: code, other: a}
    ]
  end

  defp reverse_rules(_rule), do: []

  defp add_rule(map, %{code: code} = rule) do
    Map.update(
      map,
      code,
      %{code: code, x: nil, y: nil, candidates: nil, rules: [rule]},
      fn location -> %{location | rules: location.rules ++ [rule]} end
    )
  end

  def build_location(%{
        "code" => code,
        "between" => "",
        "offset" => "",
        "exact_x" => x,
        "exact_y" => y
      }) do
    %{
      code: code,
      type: :exact,
      x: String.to_integer(x),
      y: String.to_integer(y)
    }
  end

  def build_location(%{
        "code" => code,
        "exact" => "",
        "offset" => "",
        "between_a" => a,
        "between_b" => b
      }) do
    %{
      code: code,
      type: :between,
      a: a,
      b: b
    }
  end

  def build_location(%{
        "code" => code,
        "exact" => "",
        "between" => "",
        "offset_x" => x,
        "offset_y" => y,
        "offset_code" => offset_code
      }) do
    offset_x = String.to_integer(x)
    offset_y = String.to_integer(y)

    %{
      code: code,
      type: :offset,
      offset_x: offset_x,
      offset_y: offset_y,
      offset_code: offset_code
    }
  end

  def mentions?(%{rules: rules}, code), do: Enum.any?(rules, &mentions?(&1, code))
  def mentions?(%{type: :offset, offset_code: offset_code}, code), do: code == offset_code
  def mentions?(%{type: :exact, code: exact_code}, code), do: code == exact_code
  def mentions?(%{type: :between, a: a_code, b: b_code}, code), do: code in [a_code, b_code]

  def mentions?(%{type: :reverse_between, middle: middle, other: other}, code),
    do: code in [middle, other]

  def solved?(nil), do: false
  def solved?(%{x: nil, y: nil}), do: false
  def solved?(_), do: true

  def known?(nil), do: false
  def known?(%{candidates: nil}), do: false
  def known?(_), do: true

  def can_solve?(_map, %{type: :exact}), do: true

  def can_solve?(map, %{type: :offset, offset_code: code}),
    do: known?(Map.get(map, code))

  def can_solve?(map, %{type: :between, a: a, b: b}),
    do: known?(Map.get(map, a)) and known?(Map.get(map, b))

  def can_solve?(map, %{type: :reverse_between, middle: middle, other: other}),
    do: known?(Map.get(map, middle)) and known?(Map.get(map, other))

  def solve(_map, %{type: :exact, x: x, y: y}), do: {[x], [y]}

  def solve(map, %{type: :offset, offset_code: other, offset_x: dx, offset_y: dy}) do
    {xs, ys} = candidates(map, other)
    {Enum.map(xs, &(&1 + dx)), Enum.map(ys, &(&1 + dy))}
  end

  def solve(map, %{type: :between, a: a, b: b}) do
    {axs, ays} = candidates(map, a)
    {bxs, bys} = candidates(map, b)

    midpoint = fn {i, j} -> Kernel.div(i + j, 2) end

    {axs |> cartesian_product(bxs) |> Enum.map(midpoint),
     ays |> cartesian_product(bys) |> Enum.map(midpoint)}
  end

  def solve(map, %{type: :reverse_between, middle: middle, other: other}) do
    {mxs, mys} = candidates(map, middle)
    {oxs, oys} = candidates(map, other)

    reverse = fn {m, o} -> reverse_midpoint(m, o) end

    {mxs |> cartesian_product(oxs) |> Enum.flat_map(reverse),
     mys |> cartesian_product(oys) |> Enum.flat_map(reverse)}
  end

  defp reverse_midpoint(mid, other) do
    (2 * mid - 1)..(2 * mid + 1)
    |> Enum.filter(&(Kernel.div(&1, 2) == mid))
    |> Enum.map(&(&1 - other))
  end

  defp candidates(map, code) do
    %{candidates: {xs, ys}} = Map.fetch!(map, code)
    {xs, ys}
  end
end
