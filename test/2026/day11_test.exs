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

  test "part two example" do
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

    assert 40 == solve(input, :part_two)
  end

  # The matching part comes first (transformed), then the untouched part.
  defp split(range, a, operator, b, comparison, cond_value) do
    Solution.maybe_split(range, %{
      "a" => a,
      "operator" => operator,
      "b" => b,
      "comparison" => comparison,
      "cond_value" => cond_value
    })
  end

  describe "acc is leftside" do
    test "a wide range is split into two ranges" do
      assert [{551, 10_050}, {-10_000, 500}] = split({-10_000, 10_000}, "acc", "+", 50, ">", 500)
    end

    test "subtraction shifts the matching part down" do
      assert [{451, 9_950}, {-10_000, 500}] = split({-10_000, 10_000}, "acc", "-", 50, ">", 500)
    end

    test "-10000..500 range is not split when the condition is bigger than 500" do
      assert [{-10_000, 500}] = split({-10_000, 500}, "acc", "+", 50, ">", 500)
    end

    test "500..10000 range is not split when the condition is less than 500" do
      assert [{500, 10_000}] = split({500, 10_000}, "acc", "+", 50, "<", 500)
    end

    test "500..600 range is split when the condition is less than 550" do
      assert [{550, 599}, {550, 600}] = split({500, 600}, "acc", "+", 50, "<", 550)
    end

    test "500..600 range is split when the condition is bigger than 550" do
      assert [{601, 650}, {500, 550}] = split({500, 600}, "acc", "+", 50, ">", 550)
    end
  end

  describe "acc is rightside" do
    test "a wide range is split into two ranges" do
      assert [{551, 10_050}, {-10_000, 500}] = split({-10_000, 10_000}, 50, "+", "acc", ">", 500)
    end

    test "subtracting acc flips the matching part" do
      assert [{-9_950, -451}, {-10_000, 500}] = split({-10_000, 10_000}, 50, "-", "acc", ">", 500)
    end

    test "-10000..500 range is not split when the condition is bigger than 500" do
      assert [{-10_000, 500}] = split({-10_000, 500}, 50, "+", "acc", ">", 500)
    end

    test "500..10000 range is not split when the condition is less than 500" do
      assert [{500, 10_000}] = split({500, 10_000}, 50, "+", "acc", "<", 500)
    end

    test "500..600 range is split when the condition is less than 550" do
      assert [{550, 599}, {550, 600}] = split({500, 600}, 50, "+", "acc", "<", 550)
    end

    test "500..600 range is split when the condition is bigger than 550" do
      assert [{601, 650}, {500, 550}] = split({500, 600}, 50, "+", "acc", ">", 550)
    end
  end

  @part_two_solution 193_748_001_368_218

  test "part two solution" do
    assert {:ok, @part_two_solution} == AoC.run(2026, 11, :part_two)
  end
end
