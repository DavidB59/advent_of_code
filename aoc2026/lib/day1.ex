defmodule Day1 do
  def part_one do
    search_aparatus(:desc)
  end

  def part_two do
    search_aparatus(:asc)
  end

  def search_aparatus(direction) do
    parse()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_, frequency} -> frequency end, direction)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product()
  end

  def parse do
    "day1"
    |> Parser.read_file()
    |> Enum.reject(&(&1 == ""))
    |> Enum.map(&String.to_integer/1)
  end
end
