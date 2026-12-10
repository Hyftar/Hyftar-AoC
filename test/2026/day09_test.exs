defmodule HyftarAoc.Solutions.Y26.Day09Test do
  alias AoC.Input, warn: false
  alias HyftarAoc.Solutions.Y26.Day09, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp parse(input, part) do
    input
    |> Input.as_file()
    |> Solution.parse(part)
  end

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  @all_shapes ["|", "-", "F", "7", "L", "J"]

  defp candidates(input) do
    input
    |> parse(:part_two)
    |> Enum.reject(fn {_pos, char} -> char == "#" end)
    |> Map.new(fn
      {pos, "."} -> {pos, @all_shapes}
      {pos, char} -> {pos, [char]}
    end)
  end

  defp propagated(input) do
    candidates = candidates(input)
    {:ok, candidates} = Solution.propagate(candidates, Map.keys(candidates))
    candidates
  end

  defp board(candidates) do
    candidates
    |> Map.new(fn {pos, [shape]} -> {pos, shape} end)
    |> print()
  end

  defp print(map), do: Solution.print_board(map) <> "\n"

  describe "part one" do
    test "detects connected cells" do
      ~S"""
      F.F
      ||.
      L-J
      """
      |> parse(:part_one)
      |> then(fn map ->
        neighbours = Solution.neighbours(map, {1, 0})

        assert "." === Map.get(map, {1, 0})

        assert [
                 {{1, 0}, "F", false},
                 {{-1, 0}, "F", true},
                 {{0, 1}, "|", true},
                 {{0, -1}, nil, false}
               ] === neighbours

        assert "7" ===
                 neighbours
                 |> Enum.filter(fn {_delta, _char, connected} -> connected end)
                 |> Solution.guess_shape(2)
      end)
    end

    test "filled board example" do
      expected =
        ~S"""
        F7F-.....7
        |||F..|L..
        ..||FJL-..
        ...LJF-..J
        L..7#L..-7
        F..JF-.F7|
        |F7#L..|||
        |||F...JLJ
        ||||..---7
        LJLJL----J
        """

      ~S"""
      ..........
      .|.F..|...
      ..|....-..
      ...L.F-..J
      L...#...-.
      .....-...|
      ..7#L..|..
      |.........
      ..||..-.-.
      ..........
      """
      |> parse(:part_one)
      |> Solution.fill_certain_cells()
      |> then(&Solution.print_board/1)
      |> then(fn actual ->
        assert String.trim(expected) == String.trim(actual)
      end)
    end

    test "example 1" do
      input = ~S"""
      ...#..
      ......
      F...F.
      L..7..
      ......
      ...#..
      """

      assert 290_521 == solve(input, :part_one)
    end

    test "example 2" do
      input = ~S"""
      ..........
      .|.F..|...
      ..|....-..
      ...L.F-..J
      L...#...-.
      .....-...|
      ..7#L..|..
      |.........
      ..||..-.-.
      ..........
      """

      assert 1_853_455 == solve(input, :part_one)
    end

    test "count is correct without having to guess any tiles" do
      input = ~S"""
      F-7
      |#|
      L-J
      """

      assert 50104 == solve(input, :part_one)
    end

    @part_one_solution 8_055_099_007

    test "solution" do
      assert {:ok, @part_one_solution} == AoC.run(2026, 9, :part_one)
    end
  end

  describe "part two" do
    setup [:shape_next_to_a_pipe, :fills_of_a_four_by_four_board]

    test "opens?/2: a pipe opens on exactly its two sides" do
      assert Solution.opens?("F", {1, 0})
      assert Solution.opens?("F", {0, 1})
      refute Solution.opens?("F", {-1, 0})
      refute Solution.opens?("F", {0, -1})
    end

    test "opens?/2: empty cells, walls and cells off the board never open" do
      refute Solution.opens?(".", {1, 0})
      refute Solution.opens?("#", {1, 0})
      refute Solution.opens?(nil, {1, 0})
    end

    test "supported?/3: a shape that links back to a pipe opening toward it is supported",
         %{next_to_pipe: candidates} do
      assert Solution.supported?(candidates, {1, 0}, "7")
      assert Solution.supported?(candidates, {0, 1}, "L")
    end

    test "supported?/3: a shape that ignores a pipe opening toward it is not supported",
         %{next_to_pipe: candidates} do
      refute Solution.supported?(candidates, {0, 1}, "-")
    end

    test "supported?/3: a shape that opens off the board is not supported",
         %{next_to_pipe: candidates} do
      refute Solution.supported?(candidates, {1, 0}, "-")
      refute Solution.supported?(candidates, {1, 0}, "|")
    end

    test "supported?/3: a shape that opens into a wall is not supported" do
      candidates =
        candidates(~S"""
        F.
        #.
        """)

      refute Solution.supported?(candidates, {0, 0}, "F")
    end

    test "propagate/2: cells with a single possible shape are filled in" do
      candidates =
        propagated(~S"""
        ..
        ..
        """)

      assert ~S"""
             F7
             LJ
             """ == board(candidates)
    end

    test "propagate/2: a forced cell narrows down its neighbours in turn" do
      candidates =
        propagated(~S"""
        ...
        ...
        """)

      assert ~S"""
             F-7
             L-J
             """ == board(candidates)
    end

    test "propagate/2: cells with several options left keep all of them",
         %{four_by_four: candidates} do
      assert ["F"] == candidates[{0, 0}]
      assert ["-", "7"] == candidates[{1, 0}]
      assert @all_shapes == candidates[{1, 1}]
    end

    test "propagate/2: a cell left with no possible shape fails the board" do
      candidates =
        candidates(~S"""
        F#
        ..
        """)

      assert :error == Solution.propagate(candidates, Map.keys(candidates))
    end

    test "trace_pipe/5: a closed loop is reported as closed with its size" do
      candidates =
        candidates(~S"""
        F7
        LJ
        """)

      assert {_seen, 4, true} =
               Solution.trace_pipe([{0, 0}], candidates, MapSet.new([{0, 0}]), 1, true)
    end

    test "trace_pipe/5: a pipe with a loose end is reported as open" do
      candidates =
        candidates(~S"""
        F-..
        ....
        """)

      assert {_seen, 2, false} =
               Solution.trace_pipe([{0, 0}], candidates, MapSet.new([{0, 0}]), 1, true)
    end

    test "check_loops/2: a loop covering the whole board is accepted" do
      candidates =
        candidates(~S"""
        F7
        LJ
        """)

      assert :ok == Solution.check_loops(candidates, Map.keys(candidates))
    end

    test "check_loops/2: a pipe that isn't closed yet is accepted" do
      candidates =
        candidates(~S"""
        F-..
        ....
        """)

      assert :ok == Solution.check_loops(candidates, Map.keys(candidates))
    end

    test "check_loops/2: a closed loop that leaves cells out is rejected" do
      candidates =
        candidates(~S"""
        F7..
        LJ..
        """)

      assert :error == Solution.check_loops(candidates, Map.keys(candidates))
    end

    test "check_loops/2: only the pipes going through the given cells are checked" do
      candidates =
        candidates(~S"""
        F7..
        LJ..
        """)

      assert :ok == Solution.check_loops(candidates, [{2, 0}, {3, 1}])
    end

    test "undecided_regions/1: cells split by walls or decided pipes form separate regions" do
      regions =
        ~S"""
        .#.
        .#.
        """
        |> candidates()
        |> Solution.undecided_regions()
        |> Enum.map(&Enum.sort/1)
        |> Enum.sort()

      assert [[{0, 0}, {0, 1}], [{2, 0}, {2, 1}]] == regions
    end

    test "undecided_regions/1: a fully decided board has no regions" do
      candidates =
        candidates(~S"""
        F7
        LJ
        """)

      assert [] == Solution.undecided_regions(candidates)
    end

    test "region_fills/2: each fill is found by guessing and backtracking",
         %{four_by_four_fills: boards} do
      expected = [
        ~S"""
        F--7
        |F7|
        ||||
        LJLJ
        """,
        ~S"""
        F--7
        |F-J
        |L-7
        L--J
        """,
        ~S"""
        F7F7
        ||||
        |LJ|
        L--J
        """,
        ~S"""
        F7F7
        |LJ|
        |F7|
        LJLJ
        """,
        ~S"""
        F--7
        L-7|
        F-J|
        L--J
        """,
        ~S"""
        F--7
        L7FJ
        FJL7
        L--J
        """
      ]

      assert Enum.sort(expected) == Enum.sort(boards)
    end

    test "region_fills/2: fills that close a smaller loop are left out",
         %{four_by_four_fills: boards} do
      refute ~S"""
             F7F7
             LJLJ
             F7F7
             LJLJ
             """ in boards

      refute ~S"""
             F--7
             |F7|
             |LJ|
             L--J
             """ in boards
    end

    test "solve_regions/2: the board ends up fully decided with a single loop",
         %{four_by_four: candidates} do
      assert {:ok, solved} =
               Solution.solve_regions(candidates, Solution.undecided_regions(candidates))

      assert Enum.all?(solved, fn {_pos, shapes} -> length(shapes) == 1 end)
      assert :ok == Solution.check_loops(solved, Map.keys(solved))
    end

    @part_two_solution 8_729_634_752
    test "solution" do
      assert {:ok, @part_two_solution} == AoC.run(2026, 9, :part_two)
    end
  end

  defp shape_next_to_a_pipe(_context) do
    %{
      next_to_pipe:
        candidates(~S"""
        F.
        ..
        """)
    }
  end

  defp fills_of_a_four_by_four_board(_context) do
    candidates =
      propagated(~S"""
      ....
      ....
      ....
      ....
      """)

    [region] = Solution.undecided_regions(candidates)

    fills =
      candidates
      |> Solution.region_fills(region)
      |> Enum.map(&board(Map.merge(candidates, &1)))

    %{four_by_four: candidates, four_by_four_fills: fills}
  end
end
