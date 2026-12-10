defmodule HyftarAoc.Solutions.Y26.Day10 do
  alias AoC.Input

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

  @directions [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]
  def neighbours(maze, {{x, y}, _char}) do
    @directions
    |> Enum.map(fn {dx, dy} ->
      pos = {dx + x, dy + y}
      {pos, Map.get(maze, pos)}
    end)
    |> Enum.reject(fn {_, char} -> char in ["#", nil] end)
  end

  # def part_two(problem) do
  #   problem
  # end
end
