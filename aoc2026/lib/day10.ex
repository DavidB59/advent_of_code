defmodule Day10 do
  def part_one(file \\ 9) do
    parse(file)
  end

  def part_two do
    parse()
  end

  def parse(file \\ 9) do
    file
    |> Parser.read_file()
    |> Utils.to_xy_map()
  end
end
