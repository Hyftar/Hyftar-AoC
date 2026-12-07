defmodule HyftarAoc.Solutions.Y26.Day04Test do
  alias AoC.Input, warn: false
  alias HyftarAoc.Solutions.Y26.Day04, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  test "r? pattern matches chunk ?o" do
    assert {"ro", true} == Solution.matches_chunk?("?o", "r?")
  end

  test "?o pattern matches chunk r?" do
    assert {"ro", true} == Solution.matches_chunk?("r?", "?o")
  end

  test "r?o pattern matches chunk rvo" do
    assert {"rvo", true} == Solution.matches_chunk?("rvo", "r?o")
  end

  test "r?o pattern matches rbor" do
    assert {"rbo", true} == Solution.matches?("rbor", "r?o")
  end

  test "r? pattern does not match line r?o?" do
    assert {"r?", false} == Solution.matches?("r?o?", "r?")
  end

  test "? pattern matches rrrrrrr" do
    assert {"r", true} == Solution.matches?("rrrrrrr", "?")
  end

  test "rgb pattern matches rgbr" do
    assert {"rgb", true} == Solution.matches?("rgbr", "rgb")
  end

  test "rgbrrbgr pattern does matches rg?rr?grrgbrr??rrg???bgr" do
    assert {"rgbrrbgr", true} == Solution.matches?("rg?rr?grrgbrr??rrg???bgr", "rgbrrbgr")
  end

  test "rgb pattern does not match r???rg??rg" do
    assert {"rgb", false} == Solution.matches?("r???rg??rg", "rgb")
  end

  test "rgb pattern does not match rgbrgbvrgb" do
    assert {"rgb", false} == Solution.matches?("rgbrgbvrgb", "rgb")
  end

  test "part one example 1" do
    input = ~S"""
    rgbrgbrgbr
    """

    assert 3 == solve(input, :part_one)
  end

  test "part one example 2" do
    input = ~S"""
    ?rv
    """

    assert 2 == solve(input, :part_one)
  end

  test "part one example 3" do
    input = ~S"""
    o??v???y
    """

    assert 5 == solve(input, :part_one)
  end

  test "part one example 4" do
    input = ~S"""
    ??bg?v??
    """

    assert 4 == solve(input, :part_one)
  end

  test "barcode with only one known can be repeated" do
    input = ~S"""
    ??b?????
    """

    assert 1 == solve(input, :part_one)
  end

  test "fully-illegible barcode can be replaced by sending the printer any inst" do
    input = ~S"""
    ????????
    """

    assert 1 == solve(input, :part_one)
  end

  test "full part 1 example" do
    input = ~S"""
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """

    assert 16 == solve(input, :part_one)
  end

  @part_one_solution 7862

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 4, :part_one)
  end

  @part_two_solution 1749

  test "part two solution" do
    assert {:ok, @part_two_solution} == AoC.run(2026, 4, :part_two)
  end
end
