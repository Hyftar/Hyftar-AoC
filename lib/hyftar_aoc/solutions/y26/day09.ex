defmodule HyftarAoc.Solutions.Y26.Day09 do
  alias AoC.Input

  alias HyftarAoc.Helpers.Tuple

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.map(fn {line, y} -> {String.split(line, "", trim: true), y} end)
    |> Enum.flat_map(fn {line, y} ->
      line
      |> Enum.with_index()
      |> Enum.map(fn {e, x} -> {x, y, e} end)
    end)
    |> Enum.reduce(
      %{},
      fn {x, y, e}, acc ->
        Map.put(acc, {x, y}, e)
      end
    )
  end

  def part_one(problem) do
    fill_board(problem)
    |> score()
  end

  def fill_board(map, step \\ 1) do
    next_map =
      map
      |> Enum.reduce(
        map,
        fn {pos, char}, next_map ->
          if char == "." do
            Map.put(next_map, pos, fill_shape(next_map, pos))
          else
            next_map
          end
        end
      )

    if map != next_map do
      fill_board(next_map, step + 1)
    else
      next_map
    end
  end

  def fill_shape(map, position) do
    connected =
      neighbours(map, position)
      |> Enum.filter(fn {_delta, _char, connected} -> connected end)

    definite = Enum.reject(connected, fn {_delta, char, _connected} -> char == "." end)

    cond do
      length(definite) == 2 -> guess_shape(definite, 2)
      length(definite) < 2 and length(connected) == 2 -> guess_shape(connected, 2)
      true -> nil
    end
    |> then(fn
      nil -> Map.get(map, position)
      shape -> shape
    end)
  end

  def guess_shape(_neighbours, count) when count != 2, do: nil

  def guess_shape(neighbours, _count) do
    case neighbours do
      [{{1, 0}, _, _}, {{-1, 0}, _, _}] ->
        "-"

      [{{0, 1}, _, _}, {{0, -1}, _, _}] ->
        "|"

      [{{1, 0}, _, _}, {{0, 1}, _, _}] ->
        "F"

      [{{-1, 0}, _, _}, {{0, -1}, _, _}] ->
        "J"

      [{{1, 0}, _, _}, {{0, -1}, _, _}] ->
        "L"

      [{{-1, 0}, _, _}, {{0, 1}, _, _}] ->
        "7"

      [{a, _, _}, {b, _, _}] ->
        raise "Non supported shape: {#{Tuple.to_string(a)}, {#{Tuple.to_string(b)}}"
    end
  end

  def neighbours(map, {x, y}) do
    [
      {{1, 0}, ["-", "7", "J", "."]},
      {{-1, 0}, ["-", "F", "L", "."]},
      {{0, 1}, ["|", "L", "J", "."]},
      {{0, -1}, ["|", "F", "7", "."]}
    ]
    |> Enum.map(fn {{dx, dy} = delta, connected_chars} ->
      char = Map.get(map, {dx + x, dy + y})
      {delta, char, char in connected_chars}
    end)
  end

  def score(map) do
    map
    |> Enum.reject(fn {_, char} -> char in [".", "#"] end)
    |> Enum.reduce(
      0,
      fn
        {{x, y}, "|"}, sum -> sum + 2 * (1 + y + x * 1000)
        {{x, y}, "-"}, sum -> sum + 3 * (1 + y + x * 1000)
        {{x, y}, "F"}, sum -> sum + 5 * (1 + y + x * 1000)
        {{x, y}, "7"}, sum -> sum + 7 * (1 + y + x * 1000)
        {{x, y}, "L"}, sum -> sum + 11 * (1 + y + x * 1000)
        {{x, y}, "J"}, sum -> sum + 13 * (1 + y + x * 1000)
      end
    )
  end

  def print_board(map) do
    {max_x, max_y} =
      map
      |> Map.keys()
      |> Enum.reduce({0, 0}, fn {x, y}, {mx, my} -> {max(x, mx), max(y, my)} end)

    0..max_y
    |> Enum.map_join("\n", fn y ->
      0..max_x
      |> Enum.map_join(fn x -> Map.get(map, {x, y}, " ") end)
    end)
  end

  # def part_two(problem) do
  #   problem
  # end
end
