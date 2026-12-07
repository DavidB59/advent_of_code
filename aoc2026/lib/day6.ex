defmodule Day6 do
  def part_one do
    parse()
    |> peel_map()
    |> Map.keys()
  end

  def part_two() do
    parsed = parse()

    # expected_diff =
    orientation() |> point_diff() |> IO.inspect()
    #
    #     0..3
    #     |> Enum.map(fn to_take ->
    #       IO.inspect(to_take, label: "taken corner ")
    #
    #       parsed
    #       |> build_to_xy_coordinate(to_take)
    #       |> Map.new(fn {a, b} -> {b, a} end)
    #       |> Map.take(["1", "2", "3"])
    #       |> point_diff()
    #     end)
    #
    # #found that 0 is the one
    result =
      parsed
      |> build_to_xy_coordinate(1)
      |> Map.new(fn {a, b} -> {b, a} end)

    result |> Map.take(["1", "2", "3"]) |> point_diff() |> IO.inspect()
    # |> Map.take(["1", "2", "3"])
    calculate_translation(result)
    {tx, ty} = calculate_translation(result)
    {x, y} = Map.get(result, "2026")

    # IO.inspect({30, 53}, label: 'expected')
    {x + tx, y + ty}
  end

  def calculate_translation(result) do
    {x1, y1} = result["1"]
    expected = orientation()
    {ex1, ey1} = expected["1"]
    tx1 = ex1 - x1
    ty1 = ey1 - y1

    # {x2, y2} = result["2"]
    # expected = orientation()
    # {ex2, ey2} = expected["2"]
    # tx2 = ex2 - x2
    # ty2 = ey2 - y2
    # tx1 == tx2 and ty2 == ty1
    {tx1, ty1}
  end

  def point_diff(map) do
    {x1, y1} = map["1"]
    {x2, y2} = map["2"]
    {x3, y3} = map["3"]
    (x2 - x1) |> IO.inspect(label: "x2 - x1 diff")
    (x3 - x1) |> IO.inspect(label: "x3 - x1 diff")
    (x3 - x2) |> IO.inspect(label: "x3 - x2 diff")

    (y2 - y1) |> IO.inspect(label: "y2 - y1 diff")
    (y3 - y1) |> IO.inspect(label: "y3 - y1 diff")
    (y3 - y2) |> IO.inspect(label: "y3 - y2 diff")
  end

  def orientation do
    %{
      "1" => {47, 30},
      "2" => {29, 59},
      "3" => {56, 35}
    }
  end

  def parse(file \\ 6) do
    Parser.read_file(file)
    |> Enum.reduce(%{}, fn string, acc ->
      [first, list_connected_light] = String.split(string, "-")

      list_connected_light =
        list_connected_light
        |> String.split(",")

      list_connected_light
      |> Enum.reduce(acc, fn connected_light, acc2 ->
        Map.update(acc2, connected_light, [first], fn list ->
          [first | list]
        end)
      end)
      |> Map.update(first, list_connected_light, fn list -> list ++ list_connected_light end)
    end)
  end

  def peel_map(map) do
    if map_size(map) == 1 do
      map
    else
      map
      |> Enum.reduce(map, fn {key, value}, acc ->
        count = count_existing_neighbours(value, map)

        if count < 4 do
          Map.delete(acc, key)
        else
          acc
        end
      end)
      |> peel_map()
    end
  end

  def build_to_xy_coordinate(neighbours_map, to_take \\ 0) do
    # randomly pick one corner and randomly go one direction
    {key, [second, first]} =
      neighbours_map
      |> Enum.filter(fn {_key, neighbours} -> length(neighbours) == 2 end)
      |> Enum.at(to_take)

    # already_visited = MapSet.new() |> MapSet.put(key)
    coordinate_map = %{{0, 0} => key}

    neighbours_map
    |> Map.delete(key)
    |> add_line(coordinate_map, first, {0, 0}, second)
  end

  # last line
  def add_line(neighbours_map, coordinate_map, first, {x, y}, nil) do
    neighbours = Map.get(neighbours_map, first)
    count = count_existing_neighbours(neighbours, neighbours_map)

    case count do
      1 ->
        next = find_next(neighbours, neighbours_map, coordinate_map, 2)

        new_coord = Map.put(coordinate_map, {x + 1, y}, first)

        neighbours_map
        |> Map.delete(first)
        |> add_line(new_coord, next, {x + 1, y}, nil)

      # need fixing because will be three again for next line
      0 ->
        Map.put(coordinate_map, {x + 1, y}, first)
    end
  end

  # any other line
  def add_line(neighbours_map, coordinate_map, first, {x, y}, first_value_next_line) do
    neighbours = Map.get(neighbours_map, first)
    count = count_existing_neighbours(neighbours, neighbours_map)

    case count do
      2 ->
        next = find_next(neighbours, neighbours_map, coordinate_map)
        new_coord = Map.put(coordinate_map, {x + 1, y}, first)

        neighbours_map
        |> Map.delete(first)
        |> add_line(new_coord, next, {x + 1, y}, first_value_next_line)

      1 ->
        # going to next line
        # nneesd to determine first value next line
        neighbours_next_line =
          Map.get(neighbours_map, first_value_next_line)
          |> Enum.filter(&Map.get(neighbours_map, &1))

        # next first should be the one connected to corner above
        # {0, y + 1} = beginning of line
        # corner above = {1, y}D

        corner_above = Map.fetch!(coordinate_map, {1, y})

        next_first =
          Enum.find(neighbours_next_line, fn key ->
            Map.get(neighbours_map, key, []) |> Enum.member?(corner_above)
          end)

        next_value_next_line =
          (neighbours_next_line -- [next_first]) |> List.first()

        new_coord =
          coordinate_map
          |> Map.put({x + 1, y}, first)
          |> Map.put({0, y + 1}, first_value_next_line)

        neighbours_map
        |> Map.delete(first)
        |> Map.delete(first_value_next_line)
        |> add_line(new_coord, next_first, {0, y + 1}, next_value_next_line)
    end
  end

  defp find_next(list, map, coord_map, expected \\ 3) do
    Enum.filter(list, fn key ->
      case Map.get(map, key) do
        nil ->
          false

        value ->
          neighbours_count = count_existing_neighbours(value, map)
          # doubt on the correctness
          neighbours_count == expected || neighbours_count == expected - 1
      end
    end)
    |> case do
      [value] ->
        value

      # two possibilites because we're on the penultimate line
      # check which one has neighbours in existing coordinate
      candidates ->
        possible = Map.values(coord_map)

        candidates
        |> Enum.filter(fn candidate ->
          Map.get(map, candidate) |> Enum.any?(&Enum.member?(possible, &1))
        end)
        |> case do
          [result] ->
            result

          smthgelse ->
            IO.inspect(smthgelse)
            raise "boom"
        end
    end
  end

  def count_existing_neighbours(neighbours, neighbours_map) do
    neighbours
    |> Enum.map(&Map.get(neighbours_map, &1))
    |> Enum.reject(&is_nil/1)
    |> Enum.count()
  end
end
