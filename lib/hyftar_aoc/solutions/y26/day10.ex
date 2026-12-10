defmodule HyftarAoc.Solutions.Y26.Day10 do
  alias AoC.Input

  @directions [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n\n", trim: true)
    |> Enum.map(fn maze ->
      maze
      |> String.split("\n")
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} ->
        line
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.map(fn {char, x} ->
          {{x, y}, char}
        end)
      end)
      |> Map.new()
    end)
  end

  def part_one(problem) do
    problem
    |> Enum.map(fn maze ->
      maze
      |> Enum.filter(fn {_pos, char} -> char == "@" end)
      |> Enum.map(fn start ->
        maze
        |> find_path_dfs("S", [start])
        |> then(fn {true, path} -> length(path) - 1 end)
      end)
      |> Enum.sum()
    end)
    |> Enum.product()
  end

  def part_two(problem) do
    problem
    |> Enum.map(fn maze ->
      robots =
        maze
        |> Enum.filter(fn {_pos, char} -> char == "@" end)
        |> Enum.map(fn {pos, _char} -> pos end)

      {:ok, steps} = find_path_astar(maze, robots)
      steps
    end)
    |> Enum.product()
  end

  def find_path_dfs(maze, target, current_path)

  def find_path_dfs(_maze, target, [{_pos, target} | _rest] = path),
    do: {true, path}

  def find_path_dfs(maze, target, [current_tile | _rest] = path) do
    maze
    |> neighbours(current_tile)
    |> Enum.reject(fn tile -> tile in path end)
    |> Enum.find_value({false, path}, fn tile ->
      case find_path_dfs(maze, target, [tile | path]) do
        {true, _} = found -> found
        {false, _} -> nil
      end
    end)
  end

  def find_path_astar(maze, robots) do
    distances = distances_to_s(maze)

    if Enum.all?(robots, &Map.has_key?(distances, &1)) do
      open = :gb_sets.singleton({heuristic(distances, robots), 0, robots})
      astar(maze, distances, open, %{robots => 0})
    else
      :error
    end
  end

  defp astar(maze, distances, open, best) do
    if :gb_sets.is_empty(open) do
      :error
    else
      {{_estimate, steps, state}, open} = :gb_sets.take_smallest(open)

      cond do
        Map.fetch!(best, state) < steps ->
          astar(maze, distances, open, best)

        solved?(maze, state) ->
          {:ok, steps}

        true ->
          {open, best} =
            @directions
            |> Enum.map(fn dir -> Enum.map(state, &apply_direction(maze, &1, dir)) end)
            |> Enum.reduce({open, best}, fn next_state, {open, best} ->
              next_steps = steps + 1

              if Map.get(best, next_state, :infinity) <= next_steps do
                {open, best}
              else
                estimate = next_steps + heuristic(distances, next_state)

                {:gb_sets.add({estimate, next_steps, next_state}, open),
                 Map.put(best, next_state, next_steps)}
              end
            end)

          astar(maze, distances, open, best)
      end
    end
  end

  defp heuristic(distances, state) do
    state
    |> Enum.map(&Map.fetch!(distances, &1))
    |> Enum.max()
  end

  defp distances_to_s(maze) do
    targets = for {pos, "S"} <- maze, do: pos
    queue = :queue.from_list(Enum.map(targets, &{&1, 0}))
    distances_bfs(maze, queue, Map.new(targets, &{&1, 0}))
  end

  defp distances_bfs(maze, queue, distances) do
    case :queue.out(queue) do
      {:empty, _queue} ->
        distances

      {{:value, {pos, dist}}, queue} ->
        {queue, distances} =
          maze
          |> neighbours({pos, Map.fetch!(maze, pos)})
          |> Enum.reject(fn {next, _char} -> Map.has_key?(distances, next) end)
          |> Enum.reduce({queue, distances}, fn {next, _char}, {queue, distances} ->
            {:queue.in({next, dist + 1}, queue), Map.put(distances, next, dist + 1)}
          end)

        distances_bfs(maze, queue, distances)
    end
  end

  def neighbours(maze, {{x, y}, _char}) do
    @directions
    |> Enum.map(fn {dx, dy} ->
      pos = {dx + x, dy + y}
      {pos, Map.get(maze, pos)}
    end)
    |> Enum.reject(fn {_, char} -> char in ["#", nil] end)
  end

  def apply_direction(maze, {x, y} = pos, {dx, dy}) do
    next_pos = {x + dx, y + dy}

    Map.get(maze, next_pos)
    |> then(fn
      nil -> pos
      "#" -> pos
      _ -> next_pos
    end)
  end

  def solved?(maze, robots) do
    Enum.all?(
      robots,
      fn pos ->
        Map.get(maze, pos) === "S"
      end
    )
  end
end
