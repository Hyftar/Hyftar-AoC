defmodule HyftarAoc.Solutions.Y26.Day02 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.trim()
    |> String.graphemes()
  end

  def part_one(problem) do
    initial_map = Stream.cycle(["r", "o", "y", "g", "b", "v"])

    solve(problem, initial_map)
  end

  def part_two(problem) do
    initial_map = Stream.cycle(["r", "o", "y", "g", "b", "v"])

    problem
    |> Enum.sort(&(order(&1) < order(&2)))
    |> solve(initial_map)
  end

  def solve(problem, initial_map) do
    Enum.reduce(
      problem,
      {initial_map, 0},
      fn instruction, {map, total} ->
        next_index =
          map
          |> Stream.drop(1)
          |> Enum.find_index(fn x -> x == instruction end)

        next_map =
          Stream.drop(map, next_index + 1)
          |> Enum.take(6)
          |> Stream.cycle()

        {next_map, total + next_index + 1}
      end
    )
    |> then(fn {_, total} -> total end)
  end


  # ["r", "o", "y", "g", "b", "v"]
  def order("r"), do: 1
  def order("v"), do: 2
  def order("b"), do: 3
  def order("g"), do: 4
  def order("y"), do: 5
  def order("o"), do: 6
end
