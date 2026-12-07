defmodule HyftarAoc.Solutions.Y26.Day05Test do
  alias AoC.Input, warn: false
  alias HyftarAoc.Solutions.Y26.Day05, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  test "part one example gives correct keys" do
    keys =
      ~S"""
      [9] [*9] [/2] [1->9] [oct] [bksp]
      """
      |> Input.as_file()
      |> Solution.parse(:part_one)
      |> Enum.map(fn [label, content] ->
        {label, Solution.build_button(content)}
      end)
      |> then(&Map.new/1)
      |> Solution.build_map()
      |> Enum.sort()

    assert keys ==
             [
               "0",
               "1",
               "2",
               "4",
               "5",
               "8",
               "9",
               "11",
               "13",
               "36",
               "40",
               "49",
               "81",
               "89",
               "99",
               "119",
               "121",
               "143",
               "729",
               "819",
               "891",
               "999"
             ]
             |> Enum.sort()
  end

  test "part one example" do
    input = ~S"""
    [9] [*9] [/2] [1->9] [oct] [bksp]
    """

    assert 4268 == solve(input, :part_one)
  end

  @part_one_solution 19411

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 5, :part_one)
  end

  test("part two example") do
    input = ~S"""
    [9] [*9] [/2] [1->9] [oct] [bksp]
    """

    assert 35_332_647 == solve(input, :part_two)
  end

  @part_two_solution 40_602_650

  test "part two solution" do
    assert {:ok, @part_two_solution} == AoC.run(2026, 5, :part_two)
  end
end
