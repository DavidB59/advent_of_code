defmodule Day2 do
  def part_one do
    instructions = parse()
    move_robot(Day2.list_pattern(), instructions, 0)
  end

  def part_two do
    instructions = parse() |> reorder_program()
    move_robot(Day2.list_pattern(), instructions, 0)
  end

  def parse(file \\ 2) do
    file
    |> Parser.read_file()
    |> List.first()
    |> String.graphemes()
  end

  def move_robot(_pattern, [], total), do: total

  def move_robot(pattern, [instruction | rest], total) do
    movement = Enum.find_index(pattern, &(&1 == instruction)) + 1
    {to_move, remain} = Enum.split(pattern, movement)
    new_total = total + movement
    new_pattern = remain ++ to_move
    move_robot(new_pattern, rest, new_total)
  end

  def list_pattern do
    # r moved to last position because you start on it
    ["o", "y", "g", "b", "v", "r"]
  end

  # reverse list of the pattern above
  def priority_list do
    ["r", "v", "b", "g", "y", "o"]
  end

  # all the r's, then all the v's etc, because
  # the further is always the same letter = move of 6
  # when there is no more of the same letter then
  # it's the one right before in the initial pattern since it's a move a 5
  def reorder_program(program) do
    Enum.sort_by(program, fn a -> Enum.find_index(Day2.priority_list(), &(&1 == a)) end)
  end
end
