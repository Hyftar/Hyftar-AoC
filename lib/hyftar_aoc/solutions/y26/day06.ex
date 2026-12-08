defmodule HyftarAoc.Solutions.Y26.Day06 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      Regex.run(~r/(\d+)\-((?:\d+,?)+)/, line)
      |> then(fn [_, from, to] ->
        to
        |> String.split(",", trim: true)
        |> Enum.map(&String.to_integer/1)
        |> then(fn connections ->
          {String.to_integer(from), connections}
        end)
      end)
    end)
    |> Enum.reduce(
      %{},
      fn {from, connections}, acc ->
        acc
        |> build_connection(from, connections)
        |> then(fn new_map ->
          connections
          |> Enum.reduce(
            new_map,
            fn conn, map ->
              build_connection(map, conn, [from])
            end
          )
        end)
      end
    )
  end

  def part_one(map) do
    map
    |> Map.keys()
    |> Enum.filter(fn key -> type(map, key) == :corner end)
    |> Enum.map(fn corner ->
      find_distances(map, corner)
    end)
    |> then(fn [head | tail] ->
      head
      |> Enum.find(fn {key, value} ->
        tail
        |> Enum.all?(fn dists ->
          Map.get(dists, key) == value
        end)
      end)
    end)
    |> then(&Kernel.elem(&1, 0))
  end

  def part_two(map) do
    [origin | _] =
      map
      |> Map.keys()
      |> Enum.filter(fn key -> type(map, key) === :corner end)

    origin_distances = find_distances(map, origin)

    {adjacent, side_length} =
      origin_distances
      |> Enum.filter(fn {key, _value} -> type(map, key) === :corner and key !== origin end)
      |> Enum.min_by(fn {_key, value} -> value end)

    adjacent_distances = find_distances(map, adjacent)

    tentative_map =
      Map.new(map, fn {k, _} ->
        {k, locate(k, origin_distances, adjacent_distances, side_length)}
      end)

    {max_row, max_col} = tentative_map |> Map.values() |> Enum.max()

    orientations(max_row, max_col)
    |> Enum.find_value(fn orientation ->
      oriented = apply_transform(tentative_map, orientation)

      case verify(oriented) do
        nil ->
          nil

        {dr, dc} ->
          oriented
          |> Map.get(2026)
          |> then(fn {r, c} -> "#{r + dr},#{c + dc}" end)
      end
    end)
  end

  def find_distances(map, origin) when is_integer(origin),
    do: find_distances(map, [origin], MapSet.new([origin]), %{origin => 0}, 1)

  def find_distances(_map, [], _seen, distances, _steps), do: distances

  def find_distances(map, queue, seen, distances, steps) do
    next_queue =
      queue
      |> Enum.flat_map(fn key -> Map.get(map, key) end)
      |> Enum.reject(fn key -> MapSet.member?(seen, key) end)
      |> Enum.uniq()

    next_dists =
      next_queue
      |> Enum.reduce(
        distances,
        fn key, new_dists ->
          new_dists
          |> Map.put_new(key, steps)
        end
      )

    find_distances(
      map,
      next_queue,
      next_queue |> MapSet.new() |> MapSet.union(seen),
      next_dists,
      steps + 1
    )
  end

  defp build_connection(map, from, connections) do
    map
    |> Map.put_new(from, MapSet.new())
    |> Map.get_and_update(from, fn current ->
      {current, MapSet.union(current, MapSet.new(connections))}
    end)
    |> then(fn {_old, new} -> new end)
  end

  def type(map, key) do
    map
    |> Map.get(key)
    |> then(fn v -> MapSet.size(v) end)
    |> case do
      4 -> :infill
      3 -> :edge
      2 -> :corner
    end
  end

  def locate(key, origin_distances, adjacent_distances, side_length) do
    origin_distance = Map.get(origin_distances, key)
    adjacent_distance = Map.get(adjacent_distances, key)

    {
      Kernel.div(origin_distance + adjacent_distance - side_length, 2),
      Kernel.div(origin_distance - adjacent_distance + side_length, 2)
    }
  end

  @known_points [
    {1, {47, 30}},
    {2, {29, 59}},
    {3, {56, 35}}
  ]

  def verify(map) do
    @known_points
    |> Enum.map(fn {k, {x, y}} ->
      {r, c} = Map.get(map, k)
      {x - r, y - c}
    end)
    |> Enum.uniq()
    |> case do
      [offset] -> offset
      _ -> nil
    end
  end

  def transpose({row, col}), do: {col, row}
  def flip_rows({row, col}, max_row), do: {max_row - row, col}
  def flip_cols({row, col}, max_col), do: {row, max_col - col}

  def orientations(max_row, max_col) do
    fr = &flip_rows(&1, max_row)
    fc = &flip_cols(&1, max_col)

    [
      &Function.identity/1,
      fr,
      fc,
      fn pos -> pos |> fr.() |> fc.() end,
      &transpose/1,
      fn pos -> pos |> fr.() |> transpose() end,
      fn pos -> pos |> fc.() |> transpose() end,
      fn pos -> pos |> fr.() |> fc.() |> transpose() end
    ]
  end

  def apply_transform(map, transform) do
    Enum.reduce(map, %{}, fn {k, v}, new_map -> Map.put(new_map, k, transform.(v)) end)
  end
end
