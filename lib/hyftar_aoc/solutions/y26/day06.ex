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

  def part_one(problem) do
    problem
    |> Map.keys()
    |> Enum.filter(fn key -> type(problem, key) == :corner end)
    |> Enum.map(fn corner ->
      find_distances(problem, [corner], MapSet.new(), %{})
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

  # def part_two(problem) do
  #   problem
  # end

  def find_distances(map, queue, seen, distances, steps \\ 0)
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
end
