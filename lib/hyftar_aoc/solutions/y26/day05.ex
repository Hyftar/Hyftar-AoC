defmodule HyftarAoc.Solutions.Y26.Day05 do
  alias AoC.Input

  def parse(input, _part) do
    Input.read!(input)
    |> then(&Regex.scan(~r/\[(.+?)\]/, &1))
  end

  def part_one(problem) do
    problem
    |> Enum.map(fn [label, content] ->
      {label, build_button(content)}
    end)
    |> then(&Map.new/1)
    |> build_map()
    |> Enum.sum_by(&String.to_integer/1)
  end

  def part_two(problem) do
    problem
    |> Enum.map(fn [label, content] ->
      {label, build_button(content)}
    end)
    |> then(&Map.new/1)
    |> build_map(50)
    |> Enum.sum_by(&String.to_integer/1)
  end

  def build_map(buttons, presses \\ 3) do
    buttons = Map.values(buttons)
    breadth_first_search(buttons, ["0"], MapSet.new(), presses)
  end

  @max_display_size 4
  def breadth_first_search(_buttons, [], seen, _left), do: seen
  def breadth_first_search(_buttons, _queue, seen, 0), do: seen

  def breadth_first_search(buttons, queue, seen, left) do
    next =
      queue
      |> Enum.flat_map(fn display -> Enum.map(buttons, & &1.(display)) end)
      |> Enum.reject(&(String.length(&1) > @max_display_size or MapSet.member?(seen, &1)))
      |> Enum.uniq()

    breadth_first_search(buttons, next, Enum.into(next, seen), left - 1)
  end

  def build_button("bksp") do
    fn input ->
      if String.length(input) == 1 do
        "0"
      else
        String.slice(input, 0..-2//1)
      end
    end
  end

  def build_button("oct") do
    fn input ->
      input
      |> String.to_integer()
      |> Integer.to_string(8)
    end
  end

  def build_button("*" <> right) do
    right = String.to_integer(right)

    fn input ->
      input
      |> String.to_integer()
      |> Kernel.*(right)
      |> Integer.to_string()
    end
  end

  def build_button("/" <> divisor) do
    divisor = String.to_integer(divisor)

    fn input ->
      if input != "0" do
        input
        |> String.to_integer()
        |> Kernel.div(divisor)
        |> Integer.to_string()
      else
        "0"
      end
    end
  end

  def build_button(label) do
    with [_, a, b] <- Regex.run(~r/(\d+)\-\>(\d+)/, label) do
      build_replace_button(a, b)
    else
      _ ->
        build_number_button(label)
    end
  end

  def build_replace_button(a, b) do
    fn input ->
      input
      |> String.replace(a, b)
    end
  end

  def build_number_button(number) do
    fn input ->
      if input == "0" do
        number
      else
        input <> number
      end
    end
  end
end
