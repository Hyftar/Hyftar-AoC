defmodule HyftarAoc.Solutions.Y26.Day02Test do
  alias AoC.Input, warn: false
  alias HyftarAoc.Solutions.Y26.Day02, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  test "part one example 1" do
    input = ~S"""
    obbvb
    """

    assert 16 == solve(input, :part_one)
  end

  test "part one example 2" do
    input = ~S"""
    roygbv
    """

    assert 11 == solve(input, :part_one)
  end

  test "part one example 3" do
    input = ~S"""
    vbgyor
    """

    assert 30 == solve(input, :part_one)
  end

  test "part one example 4" do
    input = ~S"""
    vvvvvv
    """

    assert 35 == solve(input, :part_one)
  end

  @part_one_solution 3585

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 2, :part_one)
  end

  test "part two example 1" do
    input = ~S"""
    rybryb
    """

    assert 32 == solve(input, :part_two)
  end

  test "part two example 2" do
    input = ~S"""
    vrvbvg
    """

    assert 33 == solve(input, :part_two)
  end

  test "part two example 3" do
    input = ~S"""
    groovyyoyo
    """

    assert 55 == solve(input, :part_two)
  end

  test "part two example 4" do
    input = ~S"""
    roygbvroygbvroygbv
    """

    assert 103 == solve(input, :part_two)
  end

  @part_two_solution 5977

  test "part two solution" do
    assert {:ok, @part_two_solution} == AoC.run(2026, 2, :part_two)
  end
end
