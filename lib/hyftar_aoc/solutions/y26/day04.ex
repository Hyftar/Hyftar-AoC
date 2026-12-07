defmodule HyftarAoc.Solutions.Y26.Day04 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
  end

  def part_one(problem) do
    problem
    |> String.split("\n", trim: true)
    |> Stream.map(&find_pattern/1)
    |> Enum.sum_by(fn {pattern, _} -> String.length(pattern) end)
  end

  def part_two(problem) do
    problem
    |> String.replace("\n", "")
    |> then(fn str -> [str] end)
    |> Enum.map(&find_pattern/1)
    |> Enum.sum_by(fn {pattern, _} -> String.length(pattern) end)
  end

  def find_pattern(line) do
    find_pattern(line, String.at(line, 0))
  end

  def find_pattern(line, current_pattern) do
    matches?(line, current_pattern)
    |> then(fn
      {_, true} = res ->
        res

      {_, false} ->
        find_pattern(
          line,
          current_pattern <> "?"
        )
    end)
  end

  def matches?(line, pattern) do
    line
    |> String.graphemes()
    |> Stream.chunk_every(String.length(pattern))
    |> Stream.map(&Enum.join/1)
    |> Enum.reduce_while(
      {pattern, true},
      fn chunk, {cur_pattern, _} ->
        case matches_chunk?(chunk, cur_pattern) do
          {new_pattern, true} -> {:cont, {new_pattern, true}}
          {_, false} -> {:halt, {cur_pattern, false}}
        end
      end
    )
  end

  def matches_chunk?(chunk, pattern) do
    chunk =
      chunk
      |> String.pad_trailing(String.length(pattern), "?")
      |> String.graphemes()

    pattern
    |> String.graphemes()
    |> Stream.zip(chunk)
    |> Enum.reduce_while(
      {"", true},
      fn
        _, {_, false} = acc -> acc
        {"?", ch}, {new_pat, _} -> {:cont, {new_pat <> ch, true}}
        {ch, "?"}, {new_pat, _} -> {:cont, {new_pat <> ch, true}}
        {ch, ch}, {new_pat, _} -> {:cont, {new_pat <> ch, true}}
        {_, _}, {new_pat, _} -> {:halt, {new_pat, false}}
      end
    )
  end
end
