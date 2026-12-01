defmodule HyftarAoc.Solutions.Y26.Day01 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
  end

  def part_one(problem) do
    problem
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_, v} -> v end)
    |> Enum.reverse()
    |> Enum.take(3)
    |> Enum.reduce(1, fn {k, _}, acc -> acc * k end)
  end

  def part_two(problem) do
    problem
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_, v} -> v end)
    |> Enum.take(3)
    |> Enum.reduce(1, fn {k, _}, acc -> acc * k end)
  end
end
