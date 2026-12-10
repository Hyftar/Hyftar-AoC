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
      |> Solution.fill_board()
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

    test "example 3" do
      input = ~S"""
      F-7
      |#|
      L-J
      """

      assert 50104 == solve(input, :part_one)
    end
  end

  @part_one_solution 8_055_099_007

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 9, :part_one)
  end

  # test "part two example" do
  #   input = ~S"""
  #   This is an
  #   example input.
  #   replace with
  #   an example from
  #   the AoC website.
  #   """
  #
  #   assert CHANGE_ME == solve(input, :part_two)
  # end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 9, :part_two)
  # end
end
