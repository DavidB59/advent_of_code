defmodule Day9 do
  def part_one(file \\ 9) do
    parse(file)
    |> double_recursion()
    |> Enum.sum_by(&calculate_print_time/1)
  end

  def part_two do
    parse()
  end

  def parse(file \\ 9) do
    file
    |> Parser.read_file()
    |> Utils.to_xy_map()
  end

  def double_recursion(map) do
    1..50 |> Enum.reduce(map, fn _, map -> rebuild_until_all_found(map) end)
  end

  def rebuild_until_all_found(map) do
    new_map = rebuild_mainboard(map)

    count1 = map |> Map.values() |> Enum.filter(&(&1 == ".")) |> Enum.count()
    count2 = new_map |> Map.values() |> Enum.filter(&(&1 == ".")) |> Enum.count()

    if count1 == count2 do
      new_map
    else
      rebuild_mainboard(new_map)
    end
  end

  def rebuild_mainboard(map) do
    Enum.reduce(map, map, &do_one_point/2)
  end

  def do_one_point({position, "."}, acc) do
    connected = return_connect_and_direction(acc, position)
    # |> IO.inspect(label: "connected")

    if Enum.count(connected) == 2 do
      trace = determine_trace(position, connected)
      # IO.inspect({position, trace}, label: "new_point")
      Map.put(acc, position, trace)
    else
      acc
    end
  end

  def do_one_point(_, map), do: map

  def return_connect_and_direction(map, position) do
    neighbours =
      Enum.map(Utils.neighbours_no_diagonale(position), &{&1, Map.get(map, &1)})
      |> Enum.reject(fn {_, b} -> is_nil(b) end)

    # |> IO.inspect(label: "neighbours")

    {maybe, connected} =
      Enum.reduce(neighbours, {[], []}, fn {n_pos, n_val}, {maybe, connected} ->
        case connect_to(n_pos, n_val) do
          :unknown ->
            # it's a dot, let's assume it's a connection
            {[n_pos | maybe], connected}

          list ->
            if Enum.any?(list, fn a -> a == position end) do
              {:is_connected, n_pos}
              {maybe, [n_pos | connected]}
            else
              {maybe, connected}
            end
        end
      end)

    # |> IO.inspect(label: "reduce result")

    connected_count = Enum.count(connected)
    maybe_count = Enum.count(maybe)

    if connected_count == 2 do
      connected
    else
      if maybe_count + connected_count == 2 do
        maybe ++ connected
      else
        []
      end
    end
  end

  def connect_to(_, "#"), do: []
  def connect_to({x, y}, "L"), do: [{x, y - 1}, {x + 1, y}]
  def connect_to({x, y}, "7"), do: [{x, y + 1}, {x - 1, y}]
  def connect_to({x, y}, "J"), do: [{x, y - 1}, {x - 1, y}]
  def connect_to({x, y}, "F"), do: [{x, y + 1}, {x + 1, y}]

  def connect_to({x, y}, "|"), do: [{x, y - 1}, {x, y + 1}]
  def connect_to({x, y}, "-"), do: [{x - 1, y}, {x + 1, y}]
  def connect_to(_, "."), do: :unknown

  def determine_trace({x_trace, y_trace}, [{x1, y1}, {x2, y2}]) do
    [{x1 - x_trace, y1 - y_trace}, {x2 - x_trace, y2 - y_trace}]
    |> Enum.sort()
    |> trace()
  end

  def trace([{0, -1}, {1, 0}]), do: "L"
  def trace([{-1, 0}, {0, 1}]), do: "7"
  def trace([{-1, 0}, {0, -1}]), do: "J"
  def trace([{0, -1}, {0, 1}]), do: "|"
  def trace([{-1, 0}, {1, 0}]), do: "-"
  def trace([{0, 1}, {1, 0}]), do: "F"

  def calculate_print_time(point)

  def calculate_print_time({{x, y}, value}) do
    base_time = time_for_value(value)
    to_top = y
    to_left = x * 1000
    multiplication_factor = 1 + to_top + to_left
    base_time * multiplication_factor
  end

  def time_for_value("#"), do: 0
  def time_for_value("."), do: 0
  def time_for_value("|"), do: 2
  def time_for_value("-"), do: 3
  def time_for_value("F"), do: 5
  def time_for_value("7"), do: 7
  def time_for_value("L"), do: 11
  def time_for_value("J"), do: 13
end
