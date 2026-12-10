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
    problem
    |> fill_certain_cells()
    |> score()
  end

  def fill_certain_cells(map, step \\ 1) do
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
    |> then(fn
      ^map -> map
      next_map -> fill_certain_cells(next_map, step + 1)
    end)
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

  def part_two(problem) do
    problem
    |> solve_board()
    |> score()
  end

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

  def solve_board(map) do
    domains =
      map
      |> Enum.reject(fn {_pos, char} -> char == "#" end)
      |> Map.new(fn
        {pos, "."} -> {pos, @shapes}
        {pos, char} -> {pos, [char]}
      end)

    with {:ok, domains} <- propagate(domains, Map.keys(domains)),
         :ok <- check_loops(domains, Map.keys(domains)),
         {:ok, domains} <- solve_regions(domains, undecided_regions(domains)) do
      Map.new(map, fn {pos, char} ->
        case Map.get(domains, pos) do
          [shape] -> {pos, shape}
          nil -> {pos, char}
        end
      end)
    else
      :error -> nil
    end
  end

  def undecided_regions(domains) do
    undecided =
      domains
      |> Enum.filter(&match?({_pos, [_, _ | _]}, &1))
      |> MapSet.new(fn {pos, _shapes} -> pos end)

    Stream.unfold(undecided, fn remaining ->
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
    next =
      pos
      |> neighbour_positions()
      |> Enum.filter(&(MapSet.member?(cells, &1) and not MapSet.member?(region, &1)))

    flood_fill(next ++ queue, cells, Enum.into(next, region))
  end

  def solve_regions(domains, []), do: {:ok, domains}

  def solve_regions(domains, regions) do
    options = Enum.map(regions, &{&1, region_solutions(domains, &1)})
    {forced, open} = Enum.split_with(options, &match?({_region, [_]}, &1))

    cond do
      Enum.any?(options, &match?({_region, []}, &1)) ->
        :error

      forced != [] ->
        domains =
          Enum.reduce(forced, domains, fn {_region, [fill]}, acc -> Map.merge(acc, fill) end)

        forced_cells = Enum.flat_map(forced, &elem(&1, 0))

        with :ok <- check_loops(domains, forced_cells) do
          solve_regions(domains, Enum.map(open, &elem(&1, 0)))
        end

      true ->
        {region, fills} = Enum.min_by(open, fn {_region, fills} -> length(fills) end)
        rest = List.delete(regions, region)

        Enum.find_value(fills, :error, fn fill ->
          domains = Map.merge(domains, fill)

          with :ok <- check_loops(domains, region),
               {:ok, domains} <- solve_regions(domains, rest) do
            {:ok, domains}
          else
            :error -> nil
          end
        end)
    end
  end

  def region_solutions(domains, region) do
    case Enum.filter(region, &match?([_, _ | _], Map.fetch!(domains, &1))) do
      [] ->
        [Map.take(domains, region)]

      open_cells ->
        pos = Enum.min_by(open_cells, &length(Map.fetch!(domains, &1)))

        Enum.flat_map(Map.fetch!(domains, pos), fn shape ->
          with {:ok, domains} <-
                 propagate(Map.put(domains, pos, [shape]), neighbour_positions(pos)),
               :ok <- check_loops(domains, region) do
            region_solutions(domains, region)
          else
            :error -> []
          end
        end)
    end
  end

  def check_loops(domains, cells) do
    total = map_size(domains)

    cells
    |> Enum.reduce_while(MapSet.new(), fn pos, seen ->
      if MapSet.member?(seen, pos) or not decided?(domains, pos) do
        {:cont, seen}
      else
        case trace_pipe([pos], domains, MapSet.put(seen, pos), 1, true) do
          {_seen, size, true} when size < total -> {:halt, :error}
          {seen, _size, _closed} -> {:cont, seen}
        end
      end
    end)
    |> case do
      :error -> :error
      _seen -> :ok
    end
  end

  def trace_pipe([], _domains, seen, size, closed), do: {seen, size, closed}

  def trace_pipe([{x, y} | stack], domains, seen, size, closed) do
    [shape] = Map.fetch!(domains, {x, y})

    linked =
      @openings
      |> Map.fetch!(shape)
      |> Enum.map(fn {dx, dy} -> {x + dx, y + dy} end)
      |> Enum.filter(&decided?(domains, &1))

    new = Enum.reject(linked, &MapSet.member?(seen, &1))

    trace_pipe(
      new ++ stack,
      domains,
      Enum.into(new, seen),
      size + length(new),
      closed and length(linked) == 2
    )
  end

  def propagate(domains, []), do: {:ok, domains}

  def propagate(domains, [pos | queue]) do
    case Map.get(domains, pos) do
      nil ->
        propagate(domains, queue)

      shapes ->
        case Enum.filter(shapes, &supported?(domains, pos, &1)) do
          [] ->
            :error

          ^shapes ->
            propagate(domains, queue)

          remaining ->
            propagate(Map.put(domains, pos, remaining), neighbour_positions(pos) ++ queue)
        end
    end
  end

  def supported?(domains, {x, y}, shape) do
    Enum.all?(@directions, fn {dx, dy} = delta ->
      opens = opens?(shape, delta)

      domains
      |> Map.get({x + dx, y + dy}, [nil])
      |> Enum.any?(&(opens?(&1, {-dx, -dy}) == opens))
    end)
  end

  def decided?(domains, pos), do: match?([_], Map.get(domains, pos))

  def neighbour_positions({x, y}),
    do: Enum.map(@directions, fn {dx, dy} -> {x + dx, y + dy} end)

  def opens?(char, delta), do: delta in Map.get(@openings, char, [])
end
