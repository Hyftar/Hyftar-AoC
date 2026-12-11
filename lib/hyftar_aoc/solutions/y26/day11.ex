defmodule HyftarAoc.Solutions.Y26.Day11 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
  end

  def part_one(problem) do
    problem
    |> Enum.map(fn
      line ->
        Regex.named_captures(
          ~r/^(?<operation>acc = (?<a>acc|-?\d+) [+-] (?<b>acc|-?\d+))(?<cond>.+acc (?<comparison>[<>]) -?\d+)?$/,
          line
        )
    end)
    |> Enum.reduce(
      2026,
      fn
        %{"cond" => "", "operation" => op}, acc ->
          eval(op, acc)

        %{"cond" => cond, "operation" => op}, acc ->
          cond
          |> String.slice(4..-1//1)
          |> Code.eval_string(acc: acc)
          |> then(fn
            {true, _} -> eval(op, acc)
            _ -> acc
          end)
      end
    )
  end

  def eval(code, acc_value) do
    Code.eval_string(code, acc: acc_value)
    |> then(fn {_, [acc: acc]} -> acc end)
  end

  # def part_two(problem) do
  #   problem
  # end
end
