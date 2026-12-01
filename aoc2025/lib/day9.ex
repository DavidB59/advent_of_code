defmodule Day9 do
  require Integer
  def file, do: Parser.read_file(9)
  def test, do: Parser.read_file("test")

  def parse(input) do
    input
    |> Enum.map(&(&1 |> String.split(",") |> Enum.map(fn a -> String.to_integer(a) end)))
  end

  def part_one(input \\ test()) do
    input
    |> parse()
    |> calculate_all_areas()
    |> Enum.map(&elem(&1, 0))
    |> Enum.max()
  end

  def calculate_all_areas(list_point) do
    for i <- list_point,
        j <- list_point do
      calculate_area(i, j)
    end
  end

  def calculate_area([x1, y1], [x2, y2]) do
    four_corners = [{x1, y1}, {x2, y2}, {x2, y1}, {x1, y2}]
    {(abs(y1 - y2) + 1) * (abs(x1 - x2) + 1), four_corners}
  end

  def part_two(input \\ test()) do
    # needs to be redone, doesn't work at all
    # point_list =
    input |> parse()
    # all_areas = calculate_all_areas(point_list) |> Enum.sort(fn {a, _b}, {c, _d} -> c < a end)
    # first_point = List.first(point_list)

    # {x_lines, y_lines} = determine_lines(point_list, {[], []}, first_point)
    # x_points = Enum.map(point_list, fn [a, _] -> a end)
    # y_points = Enum.map(point_list, fn [_, b] -> b end)
    # x_max = Enum.max(x_points) |> IO.inspect(label: "x_max")
    # x_min = Enum.min(x_points) |> IO.inspect(label: "x_max")
    # y_max = Enum.max(y_points) |> IO.inspect(label: "y_max")
    # y_min = Enum.min(y_points) |> IO.inspect(label: "x_max")
    # all_points = all_points(x_min - 1, x_max + 1, y_min - 1, y_max + 1)
    # IO.inspect(Enum.count(all_points), label: "all")

    # valid_points =
    #   Enum.filter(all_points, &ray_casting(&1, x_lines, y_lines, x_max, y_max))

    # Enum.find(all_areas, fn {_area, point_list} ->
    #   all_corners_valid?(point_list, valid_points)
    # end)
  end

  def all_corners_valid?(point_list, valid_points),
    do: Enum.all?(point_list, &Enum.member?(valid_points, &1))

  def determine_lines([[x1, y1]], {y_lines, x_lines}, [x2, y2]) do
    do_tuple([x1, y1], [x2, y2], {y_lines, x_lines})
  end

  def determine_lines([[x1, y1], [x2, y2] | rest], {y_lines, x_lines}, first_point) do
    line_tuple = do_tuple([x1, y1], [x2, y2], {y_lines, x_lines})
    determine_lines([[x2, y2] | rest], line_tuple, first_point)
  end

  def do_tuple([x1, y1], [x2, y2], {y_lines, x_lines}) do
    if x1 == x2 do
      y_line = Enum.reduce(y1..y2, MapSet.new(), fn y, acc -> MapSet.put(acc, {x1, y}) end)
      {[y_line | y_lines], x_lines}
    else
      x_line = Enum.reduce(x1..x2, MapSet.new(), fn x, acc -> MapSet.put(acc, {x, y1}) end)
      {y_lines, [x_line | x_lines]}
    end
  end

  def belong_to_a_line(point, x_lines, y_lines) do
    Enum.any?(x_lines, &MapSet.member?(&1, point)) ||
      Enum.any?(y_lines, &MapSet.member?(&1, point))
  end

  def valid_test_points() do
    [
      {5, 4},
      {4, 5},
      {11, 3},
      {11, 6},
      {9, 4},
      {9, 1},
      {3, 4},
      {8, 4},
      {9, 2},
      {5, 3},
      {3, 3},
      {11, 1},
      {7, 4},
      {2, 5},
      {4, 4},
      {7, 2},
      {9, 6},
      {11, 4},
      {6, 5},
      {10, 1},
      {11, 7},
      {8, 3},
      {7, 1},
      {10, 3},
      {7, 5},
      {10, 7},
      {5, 5},
      {8, 1},
      {3, 5},
      {6, 3},
      {2, 3},
      {10, 5},
      {2, 4},
      {10, 2},
      {8, 2},
      {9, 7},
      {10, 4},
      {9, 3},
      {8, 5},
      {9, 5},
      {4, 3},
      {10, 6},
      {11, 5},
      {6, 4},
      {11, 2},
      {7, 3}
    ]
  end
end
