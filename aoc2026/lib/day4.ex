defmodule Day4 do
  def part_one do
    parse()
    |> Enum.map(&step_one/1)
    |> Enum.sum()
  end

  def part_two() do
    parse()
    |> Enum.join()
    |> step_one
  end

  def parse(file \\ 4) do
    Parser.read_file(file)
  end

  def step_one(string) do
    graphemes = String.graphemes(string)
    letters = graphemes |> Enum.reject(&(&1 == "?")) |> Enum.uniq()
    nb_letter = Enum.count(letters)
    find_minimum(graphemes, nb_letter)
  end

  def find_minimum(_, 0), do: 1

  def find_minimum(graphemes, count) do
    list = Enum.chunk_every(graphemes, count)

    valid? =
      list
      |> Enum.reduce(fn
        _, false ->
          false

        value, acc ->
          list =
            Enum.zip(value, acc)
            |> Enum.map(fn
              {a, "?"} -> a
              {"?", b} -> b
              {a, a} -> a
              _ -> false
            end)

          if Enum.all?(list), do: list, else: false
      end)

    if valid? do
      count
    else
      find_minimum(graphemes, count + 1)
    end
  end
end
