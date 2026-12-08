defmodule HyftarAoc.Solutions.Y26.Day08 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> String.split("\n", trim: true)
    |> then(fn [
                 "Seed: " <> seed,
                 "Password start: " <> password_start,
                 "Password length: " <> password_length
               ] ->
      {seed, String.to_integer(password_start), String.to_integer(password_length)}
    end)
  end

  def part_one(problem) do
    problem
    |> then(fn {seed, pswd_start, pswd_length} ->
      generate_password(seed, pswd_start, pswd_length)
    end)
  end

  def generate_password(seed, pswd_start, pswd_length, step \\ 1) do
    if long_enough?(seed, pswd_start, pswd_length) do
      String.slice(seed, pswd_start - 1, pswd_length)
    else
      seed
      |> String.slice(step - 1, step)
      |> String.reverse()
      |> then(fn slice -> seed <> slice end)
      |> generate_password(pswd_start, pswd_length, step + 1)
    end
  end

  def long_enough?(current, start, length), do: String.length(current) >= start + length

  # def part_two(problem) do
  #   problem
  # end
end
