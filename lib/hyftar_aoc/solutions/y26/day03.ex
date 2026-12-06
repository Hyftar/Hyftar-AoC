defmodule HyftarAoc.Solutions.Y26.Day03 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> Enum.map(fn line -> String.split(line, "", trim: true) |> Enum.with_index() end)
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} -> line |> Enum.map(fn {entry, x} -> {x, y, entry} end) end)
    |> Enum.reduce(
      %{},
      fn
        {x, y, "#"}, acc -> Map.put(acc, {x, y}, "#")
        {_, _, "."}, acc -> acc
      end
    )
    |> then(fn map ->
      max_x =
        map
        |> Enum.map(fn {{x, _}, _} -> x end)
        |> Enum.max()

      max_y =
        map
        |> Enum.map(fn {{_, y}, _} -> y end)
        |> Enum.max()

      {{max_x, max_y}, map}
    end)
  end

  def part_one({max, map}) do
    map
    |> Enum.sum_by(fn {{x, y}, _} ->
      recurse_count_squares({x, y}, {x + 1, y + 1}, max, map)
    end)
  end

  def part_two({_max, map}) do
    map
    |> Enum.reduce(
      [],
      fn {k, _}, squares ->
        map
        |> find_squares(k)
        |> Enum.concat(squares)
      end
    )
    |> Enum.uniq()
    |> Enum.count()
  end

  defp recurse_count_squares(initial, current, max, map, total \\ 0)

  defp recurse_count_squares(_, {cur_x, cur_y}, {max_x, max_y}, _map, total)
       when cur_x > max_x or cur_y > max_y, do: total

  defp recurse_count_squares(
         initial,
         {cur_x, cur_y} = cur_pos,
         max,
         map,
         total
       ) do
    is_rect? = is_aligned_square(map, initial, cur_pos)

    recurse_count_squares(
      initial,
      {cur_x + 1, cur_y + 1},
      max,
      map,
      if(is_rect?, do: total + 1, else: total)
    )
  end

  defp is_aligned_square(map, {initial_x, initial_y}, {cur_x, cur_y} = cur_pos) do
    Map.get(map, cur_pos) == "#" and
      Map.get(map, {initial_x, cur_y}) == "#" and
      Map.get(map, {cur_x, initial_y}) == "#"
  end

  def find_squares(map, squares \\ [], point)

  def find_squares(map, squares, point) do
    Enum.reduce(
      map,
      squares,
      fn {k, _v}, new_sq ->
        find_squares(map, [], point, k)
        |> Enum.concat(new_sq)
      end
    )
  end

  defp find_squares(map, squares, a, b) do
    find_squares(map, squares, a, b, rotate(a, b))
    |> Enum.concat(squares)
  end

  defp find_squares(map, squares, a, b, c) do
    if Map.get(map, c) == "#" and c not in [a, b] do
      find_squares(map, squares, a, b, c, complete_square(a, b, c))
    else
      []
    end
  end

  defp find_squares(map, squares, a, b, c, d) do
    if Map.get(map, d) == "#" and d not in [a, b, c] do
      [a, b, c, d]
      |> Enum.sort()
      |> then(fn new_sq -> [new_sq | squares] end)
    else
      []
    end
  end

  defp rotate({x1, y1}, {x2, y2}) do
    {dx, dy} = {x2 - x1, y2 - y1}

    {x1 - dy, y1 + dx}
  end

  defp complete_square({x1, y1} = a, {x2, y2} = b, {x3, y3} = c) do
    d_ab = dist_sq(a, b)
    d_bc = dist_sq(b, c)
    d_ac = dist_sq(a, c)

    cond do
      d_ac > d_ab -> {x1 + x3 - x2, y1 + y3 - y2}
      d_bc > d_ab -> {x2 + x3 - x1, y2 + y3 - y1}
      true -> {x1 + x2 - x3, y1 + y2 - y3}
    end
  end

  defp dist_sq({x1, y1}, {x2, y2}) do
    dx = x2 - x1
    dy = y2 - y1
    dx * dx + dy * dy
  end
end
