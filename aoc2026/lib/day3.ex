defmodule Day3 do
  def part_one do
    map = parse()
    max_length = Enum.max(map) |> elem(0) |> elem(0)
    only_tree_map = map |> Map.reject(fn {_kev, value} -> value == "." end)

    only_tree_map
    |> Enum.reduce(0, fn {key, _value}, count ->
      count + find_grid_aligned_square(key, only_tree_map, max_length)
    end)
  end

  def find_grid_aligned_square({x, y}, map, max_length) when y < max_length do
    other_trees_on_same_line =
      Enum.filter((y + 1)..max_length, fn y2 ->
        Map.get(map, {x, y2})
      end)

    other_trees_on_same_line
    |> Enum.reduce(0, fn y2, count ->
      _pos1 = {x, y}
      _pos2 = {x, y2}
      square_edge_length = y2 - y
      pos3 = {x + square_edge_length, y}
      pos4 = {x + square_edge_length, y + square_edge_length}

      if other_two_tree_exists?(map, pos3, pos4) do
        count + 1
      else
        count
      end
    end)
  end

  def find_grid_aligned_square(_, _, _), do: 0

  def part_two() do
    map = parse()
    only_tree_map = map |> Map.reject(fn {_kev, value} -> value == "." end)

    only_tree_map
    |> Enum.reduce({0, only_tree_map}, fn {key, _value}, {count, running_map} ->
      new_count = count + find_all_square(key, running_map)
      new_map = Map.delete(running_map, key)
      {new_count, new_map}
    end)
    |> elem(0)
  end

  def find_all_square({x1, y1}, map) do
    map
    |> Map.keys()
    |> Enum.reduce(0, fn
      {^x1, ^y1}, count ->
        count

      {x2, y2}, count ->
        pos3 = {_x3 = x2 + (y2 - y1), _y3 = y2 - (x2 - x1)}
        pos4 = {_x4 = x1 + (y2 - y1), _y4 = y1 - (x2 - x1)}

        if other_two_tree_exists?(map, pos3, pos4) do
          count + 1
        else
          count
        end
    end)
  end

  def parse(file \\ 3) do
    file
    |> Parser.read_file()
    |> Utils.to_xy_map()
  end

  def other_two_tree_exists?(map, pos3, pos4) do
    Enum.all?([pos3, pos4], &Map.get(map, &1))
  end
end
