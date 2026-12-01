defmodule Day12 do
  require Integer
  def file, do: Parser.read_file(12)
  def test, do: Parser.read_file("test")

  def parse(input) do
    {gift_map, gifts} =
      input
      |> Enum.chunk_by(fn a -> a == "" end)
      |> Enum.reject(&(&1 == [""]))
      |> List.pop_at(-1)

    formatted_gifts =
      gifts
      |> Map.new(fn [index | gift_shape] ->
        {nb_index, _} = Integer.parse(index)

        xy_map =
          gift_shape
          |> Utils.to_xy_map()
          # remove "." from the map
          |> Enum.reduce(%{}, fn {key, value}, acc ->
            if value == "." do
              acc
            else
              Map.put(acc, key, value)
            end
          end)

        {nb_index, xy_map}
      end)

    formatted_gift_map =
      gift_map
      |> Enum.map(fn string ->
        [map_size, gift_list] = String.split(string, ": ")

        nb_gift_list =
          gift_list
          |> String.split()
          |> Enum.map(&String.to_integer/1)
          |> Enum.with_index()

        {map_size, nb_gift_list}
      end)

    {formatted_gift_map, formatted_gifts}
  end

  def part_one(input \\ test()) do
    {gift_map, gifts} = parse(input)

    # gifts
    # |> Map.new(fn {key, value} ->
    #   {key, calculate_all_position_for_one_map(value)}
    # end)

    {gift_map, gifts}

    Enum.filter(gift_map, &solve_one(&1, gifts)) |> Enum.count()
  end

  def solve_one({size, gifts_list}, gift_map) do
    gift_size =
      Enum.map(gifts_list, fn {nb_gifts, index_key} ->
        (gift_map[index_key] |> Enum.count()) * nb_gifts
      end)
      |> Enum.sum()

    size = parse_size(size)
    size > gift_size
  end

  def parse_size(size) do
    size |> String.split("x") |> Enum.map(&String.to_integer/1) |> Enum.product()
  end

  def rotate(map) do
    # rotate by 90 = {x,y} -> {-y, x}
    # then transpose by +3 x because we don't change origin
    Map.new(map, fn {{x, y}, value} -> {{3 - y, x}, value} end)
  end

  def flip(map) do
    # flip = exchange x/y
    Map.new(map, fn {{x, y}, value} -> {{y, x}, value} end)
  end

  def calculate_all_position_for_one_map(map) do
    Enum.reduce(1..4, {map, []}, fn _, {previous, result_list} ->
      rotated = rotate(previous)
      flipped = flip(previous)
      new_list = [rotated, flipped | result_list]
      {rotated, new_list}
    end)
    |> elem(1)
  end
end
