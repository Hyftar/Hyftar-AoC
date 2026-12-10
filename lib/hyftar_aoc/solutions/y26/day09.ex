defmodule HyftarAoc.Solutions.Y26.Day09 do
  alias AoC.Input
  alias HyftarAoc.Helpers.Tuple

  @openings %{
    "|" => [{0, 1}, {0, -1}],
    "-" => [{1, 0}, {-1, 0}],
    "F" => [{1, 0}, {0, 1}],
    "7" => [{-1, 0}, {0, 1}],
    "L" => [{1, 0}, {0, -1}],
    "J" => [{-1, 0}, {0, -1}]
  }

  @shapes Map.keys(@openings)

  @directions [{1, 0}, {-1, 0}, {0, 1}, {0, -1}]

  @shape_weights %{"|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13}

  def parse(input, _part) do
    input
    |> Input.read!()
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.map(fn {char, x} -> {{x, y}, char} end)
    end)
    |> Map.new()
  end

  def part_one(board) do
    board
    |> fill_certain_cells()
    |> score()
  end

  def part_two(board) do
    board
    |> solve_board()
    |> score()
  end

  def fill_certain_cells(board) do
    board
    |> Enum.reduce(board, fn
      {pos, "."}, next_board -> Map.put(next_board, pos, fill_shape(next_board, pos))
      _cell, next_board -> next_board
    end)
    |> then(fn
      ^board -> board
      next_board -> fill_certain_cells(next_board)
    end)
  end

  def fill_shape(board, pos) do
    links = Enum.filter(neighbours(board, pos), fn {_delta, _char, linked} -> linked end)
    pipe_links = Enum.reject(links, fn {_delta, char, _linked} -> char == "." end)

    shape =
      cond do
        length(pipe_links) == 2 -> guess_shape(pipe_links, 2)
        length(pipe_links) < 2 and length(links) == 2 -> guess_shape(links, 2)
        true -> nil
      end

    shape || Map.get(board, pos)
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
        raise "Non supported shape: #{Tuple.to_string(a)}, #{Tuple.to_string(b)}"
    end
  end

  def neighbours(board, {x, y}) do
    [
      {{1, 0}, ["-", "7", "J", "."]},
      {{-1, 0}, ["-", "F", "L", "."]},
      {{0, 1}, ["|", "L", "J", "."]},
      {{0, -1}, ["|", "F", "7", "."]}
    ]
    |> Enum.map(fn {{dx, dy} = delta, linking_chars} ->
      char = Map.get(board, {x + dx, y + dy})
      {delta, char, char in linking_chars}
    end)
  end

  def score(board) do
    board
    |> Enum.reject(fn {_pos, char} -> char in [".", "#"] end)
    |> Enum.map(fn {{x, y}, shape} -> Map.fetch!(@shape_weights, shape) * (1 + y + x * 1000) end)
    |> Enum.sum()
  end

  def print_board(board) do
    {max_x, max_y} =
      board
      |> Map.keys()
      |> Enum.reduce({0, 0}, fn {x, y}, {max_x, max_y} -> {max(x, max_x), max(y, max_y)} end)

    Enum.map_join(0..max_y, "\n", fn y ->
      Enum.map_join(0..max_x, fn x -> Map.get(board, {x, y}, " ") end)
    end)
  end

  def solve_board(board) do
    candidates = initial_candidates(board)

    with {:ok, candidates} <- propagate(candidates, Map.keys(candidates)),
         :ok <- check_loops(candidates, Map.keys(candidates)),
         {:ok, candidates} <- solve_regions(candidates, undecided_regions(candidates)) do
      Map.new(board, fn {pos, char} ->
        case Map.get(candidates, pos) do
          [shape] -> {pos, shape}
          nil -> {pos, char}
        end
      end)
    else
      :error -> nil
    end
  end

  defp initial_candidates(board) do
    board
    |> Enum.reject(fn {_pos, char} -> char == "#" end)
    |> Map.new(fn
      {pos, "."} -> {pos, @shapes}
      {pos, shape} -> {pos, [shape]}
    end)
  end

  def solve_regions(candidates, []), do: {:ok, candidates}

  def solve_regions(candidates, regions) do
    fills_by_region = Enum.map(regions, &{&1, region_fills(candidates, &1)})
    {single_fill, several_fills} = Enum.split_with(fills_by_region, &match?({_region, [_]}, &1))

    cond do
      Enum.any?(fills_by_region, &match?({_region, []}, &1)) ->
        :error

      single_fill != [] ->
        candidates =
          Enum.reduce(single_fill, candidates, fn {_region, [fill]}, acc ->
            Map.merge(acc, fill)
          end)

        filled_cells = Enum.flat_map(single_fill, fn {region, _fills} -> region end)
        remaining_regions = Enum.map(several_fills, fn {region, _fills} -> region end)

        with :ok <- check_loops(candidates, filled_cells) do
          solve_regions(candidates, remaining_regions)
        end

      true ->
        {region, fills} = Enum.min_by(several_fills, fn {_region, fills} -> length(fills) end)
        remaining_regions = List.delete(regions, region)

        Enum.find_value(fills, :error, fn fill ->
          candidates = Map.merge(candidates, fill)

          with :ok <- check_loops(candidates, region),
               {:ok, candidates} <- solve_regions(candidates, remaining_regions) do
            {:ok, candidates}
          else
            :error -> nil
          end
        end)
    end
  end

  def region_fills(candidates, region) do
    case Enum.filter(region, &undecided?(candidates, &1)) do
      [] ->
        [Map.take(candidates, region)]

      undecided_cells ->
        pos = Enum.min_by(undecided_cells, &length(Map.fetch!(candidates, &1)))

        candidates
        |> Map.fetch!(pos)
        |> Enum.flat_map(fn shape ->
          with {:ok, candidates} <-
                 propagate(Map.put(candidates, pos, [shape]), neighbour_positions(pos)),
               :ok <- check_loops(candidates, region) do
            region_fills(candidates, region)
          else
            :error -> []
          end
        end)
    end
  end

  def undecided_regions(candidates) do
    undecided_cells =
      candidates
      |> Map.keys()
      |> Enum.filter(&undecided?(candidates, &1))
      |> MapSet.new()

    undecided_cells
    |> Stream.unfold(fn remaining ->
      case Enum.at(remaining, 0) do
        nil ->
          nil

        start ->
          region = flood_fill([start], remaining, MapSet.new([start]))
          {MapSet.to_list(region), MapSet.difference(remaining, region)}
      end
    end)
    |> Enum.to_list()
  end

  def flood_fill([], _cells, region), do: region

  def flood_fill([pos | queue], cells, region) do
    next_cells =
      pos
      |> neighbour_positions()
      |> Enum.filter(&(MapSet.member?(cells, &1) and not MapSet.member?(region, &1)))

    flood_fill(next_cells ++ queue, cells, Enum.into(next_cells, region))
  end

  def propagate(candidates, []), do: {:ok, candidates}

  def propagate(candidates, [pos | queue]) do
    case Map.get(candidates, pos) do
      nil ->
        propagate(candidates, queue)

      shapes ->
        case Enum.filter(shapes, &supported?(candidates, pos, &1)) do
          [] ->
            :error

          ^shapes ->
            propagate(candidates, queue)

          remaining ->
            propagate(Map.put(candidates, pos, remaining), neighbour_positions(pos) ++ queue)
        end
    end
  end

  def supported?(candidates, {x, y}, shape) do
    Enum.all?(@directions, fn {dx, dy} = delta ->
      opens_toward_neighbour = opens?(shape, delta)

      candidates
      |> Map.get({x + dx, y + dy}, [nil])
      |> Enum.any?(&(opens?(&1, {-dx, -dy}) == opens_toward_neighbour))
    end)
  end

  def check_loops(candidates, cells) do
    cell_count = map_size(candidates)

    cells
    |> Enum.reduce_while(MapSet.new(), fn pos, seen ->
      if MapSet.member?(seen, pos) or not decided?(candidates, pos) do
        {:cont, seen}
      else
        case trace_pipe([pos], candidates, MapSet.put(seen, pos), 1, true) do
          {_seen, pipe_length, true} when pipe_length < cell_count -> {:halt, :error}
          {seen, _pipe_length, _closed} -> {:cont, seen}
        end
      end
    end)
    |> case do
      :error -> :error
      _seen -> :ok
    end
  end

  def trace_pipe([], _candidates, seen, pipe_length, closed), do: {seen, pipe_length, closed}

  def trace_pipe([{x, y} | stack], candidates, seen, pipe_length, closed) do
    [shape] = Map.fetch!(candidates, {x, y})

    linked_cells =
      @openings
      |> Map.fetch!(shape)
      |> Enum.map(fn {dx, dy} -> {x + dx, y + dy} end)
      |> Enum.filter(&decided?(candidates, &1))

    new_cells = Enum.reject(linked_cells, &MapSet.member?(seen, &1))

    trace_pipe(
      new_cells ++ stack,
      candidates,
      Enum.into(new_cells, seen),
      pipe_length + length(new_cells),
      closed and length(linked_cells) == 2
    )
  end

  def decided?(candidates, pos), do: match?([_], Map.get(candidates, pos))

  def undecided?(candidates, pos), do: match?([_, _ | _], Map.get(candidates, pos))

  def neighbour_positions({x, y}), do: Enum.map(@directions, fn {dx, dy} -> {x + dx, y + dy} end)

  def opens?(char, delta), do: delta in Map.get(@openings, char, [])
end
