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
    nb_letter = graphemes |> Enum.reject(&(&1 == "?")) |> Enum.uniq() |> Enum.count()
    find_minimum(graphemes, nb_letter)
  end

  def find_minimum(_, 0), do: 1

  def find_minimum(graphemes, count) do
    list = Enum.chunk_every(graphemes, count)

    valid? =
      Enum.reduce(list, fn
        _, false ->
          false

        value, pattern ->
          value
          |> Enum.zip(pattern)
          |> Enum.reduce_while([], fn
            {a, "?"}, pattern -> {:cont, pattern ++ [a]}
            {"?", b}, pattern -> {:cont, pattern ++ [b]}
            {a, a}, pattern -> {:cont, pattern ++ [a]}
            _, _ -> {:halt, false}
          end)
      end)

    if valid? do
      count
    else
      find_minimum(graphemes, count + 1)
    end
  end
end
