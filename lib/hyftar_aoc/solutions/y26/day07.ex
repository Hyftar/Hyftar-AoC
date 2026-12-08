defmodule HyftarAoc.Solutions.Y26.Day07 do
  alias AoC.Input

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
    |> Enum.reduce(
      %{},
      fn %{code: code} = location, acc ->
        Map.put(acc, code, location)
      end
    )
  end

  def recurse_solve(map, []), do: map

  def recurse_solve(map, queue) do
    Enum.reduce(
      queue,
      {map, []},
      fn location, {next_map, next_queue} ->
        if can_solve?(next_map, location) do
          {Map.put(next_map, location, solve(next_map, location)), next_queue}
        else
          {next_map, enqueue(Map.get(next_map, location), next_queue)}
        end
      end
    )
    |> then(fn {next_map, next_queue} ->
      recurse_solve(next_map, next_queue)
    end)
  end

  def enqueue(%{type: :exact}, queue), do: queue

  def enqueue(%{type: :between, a: a, b: b, code: code}, queue) do
    [a, b, code | queue]
  end

  def enqueue(%{type: :offset, offset_code: other, code: code}, queue) do
    [other, code | queue]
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
      b: b,
      x: nil,
      y: nil,
      solve: fn {ax, ay}, {bx, by} -> {Kernel.div(ax + bx, 2), Kernel.div(ay + by, 2)} end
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
      offset_code: offset_code,
      x: nil,
      y: nil,
      solve: fn {x, y} -> {x + offset_x, y + offset_y} end
    }
  end

  def can_solve?(map, key) do
    case Map.fetch!(map, key) do
      %{type: :offset, offset_code: code} ->
        Map.fetch!(map, code)
        |> then(fn
          %{x: nil, y: nil} -> false
          _ -> true
        end)

      %{type: :between, a: a, b: b} ->
        [
          Map.fetch!(map, a),
          Map.fetch!(map, b)
        ]
        |> Enum.all?(fn
          %{x: nil, y: nil} -> false
          _ -> true
        end)

      %{type: :exact} ->
        true
    end
  end

  def solve(map, code) do
    location = Map.fetch!(map, code)

    {x, y} =
      case location do
        %{type: :exact, x: x, y: y} ->
          {x, y}

        %{type: :offset, offset_code: other, solve: func} ->
          func.(coordinates(map, other))

        %{type: :between, a: a, b: b, solve: func} ->
          func.(coordinates(map, a), coordinates(map, b))
      end

    Map.merge(location, %{x: x, y: y})
  end

  defp coordinates(map, code) do
    %{x: x, y: y} = Map.fetch!(map, code)
    {x, y}
  end

  def part_one(problem) do
    problem
    |> recurse_solve(["SHOVEL"])
    |> Map.fetch!("SHOVEL")
    |> then(fn %{x: x, y: y} -> "#{x},#{y}" end)
  end

  def part_two(problem) do
    problem
    |> recurse_solve(["X"])
    |> Map.fetch!("X")
    |> then(fn %{x: x, y: y} -> "#{x},#{y}" end)
  end
end
