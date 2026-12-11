defmodule HyftarAoc.Solutions.Y26.Day11Test do
  alias AoC.Input, warn: false
  alias HyftarAoc.Solutions.Y26.Day11, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  test "part one example" do
    input = ~S"""
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
    """

    assert 3545 == solve(input, :part_one)
  end

  @part_one_solution 223_195_049

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 11, :part_one)
  end

  #   test "part two example" do
  #     input = ~S"""
  #     acc = acc + 48 if acc < 460
  #     acc = 1538 - acc
  #     acc = 2109 - acc if acc > 1055
  #     acc = acc + 513
  #     acc = acc + -8 if acc > 1554
  #     acc = 3937 - acc
  #     acc = 4773 - acc if acc > 2385
  #     acc = acc + 1 if acc > 2380
  #     acc = 4765 - acc if acc < 2382
  #     acc = acc + -1 if acc < 2384
  #     acc = 4769 - acc if acc < 2385
  #     acc = acc + -359
  #     """
  #
  #     assert 40 == solve(input, :part_two)
  #   end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 11, :part_two)
  # end
end
