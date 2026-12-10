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

  def part_one({seed, pswd_start, pswd_length}) do
    reverse_generate_password(seed, pswd_start, pswd_length)
  end

  # Naive implementation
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

  def part_two({seed, start, length}) do
    reverse_generate_password(seed, start + 100_000_000_000_000, length)
  end

  def reverse_generate_password(seed, start, length) do
    Range.new(0, length - 1)
    |> Enum.map(fn idx ->
      char_at(seed, String.length(seed), start + idx - 1)
    end)
    |> Enum.join()
  end

  def char_at(seed, seed_length, index) when index < seed_length, do: String.at(seed, index)

  def char_at(seed, seed_length, index) do
    step_index = step_index(seed_length, index)
    chunk_position = chunk_position(seed_length, step_index, index)
    next_index = previous_letter_index(step_index, chunk_position)

    char_at(seed, seed_length, next_index)
  end

  def step_index(seed_length, char_index) do
    Kernel.div(1 + Math.isqrt(8 * (char_index - seed_length) + 1), 2)
  end

  def chunk_position(seed_length, step_index, char_index) do
    char_index - seed_length - Kernel.div(step_index * (step_index - 1), 2)
  end

  def previous_letter_index(step_index, chunk_position) do
    2 * step_index - 2 - chunk_position
  end
end
