# defmodule Day7 do
#   def part_one do
#     # instructions = parse() |> Map.new(fn {a, b, c} -> {b, {a, c}} end)
#     instructions = parse_part_two()
#     {{x, y}, _new_map} = find_shovel(instructions)
#     {trunc(x), trunc(y)}
#   end
#
#   def part_two do
#     all_instructions = parse_part_two()
#     # _positions = instructions |> Enum.map(&elem(&1, 1)) |> Enum.uniq()
#     #
#     #     all_instructions =
#     #       instructions
#     #       |> Enum.reduce(%{}, fn {a, b, c}, acc ->
#     #         default = [{a, c}]
#     #         Map.update(acc, b, default, fn current -> current ++ default end)
#     #       end)
#
#     keys =
#       all_instructions
#       |> Map.keys()
#
#     map1 = find_many_times(keys, all_instructions)
#
#     all_instructions
#     |> Enum.reject(fn {_, v} -> is_list(v) end)
#     |> Enum.count()
#     |> IO.inspect(label: "count tuple")
#
#     map1
#     |> Enum.reject(fn {_, v} -> is_list(v) end)
#     |> Enum.count()
#     |> IO.inspect(label: "count tuple")
#
#     map2 = find_many_times(keys, map1)
#
#     map2
#     |> Enum.reject(fn {_, v} -> is_list(v) end)
#     |> Enum.count()
#     |> IO.inspect(label: "count tuple")
#
#     map3 = find_many_times(keys, map2)
#
#     map3
#     |> Enum.reject(fn {_, v} -> is_list(v) end)
#     |> Enum.count()
#     |> IO.inspect(label: "count tuple")
#
#     find_shovel(map3, "X")
#   end
#
#   def find_many_times(keys, instructions) do
#     keys
#     |> Enum.reduce(instructions, fn key, acc ->
#       {coordinate, new_map} = find_shovel(acc, key)
#       acc = new_map |> Map.reject(fn {_, v} -> is_nil(v) end) |> Map.merge(acc)
#       # IO.inspect(new_map, label: "new_map")
#
#       case coordinate do
#         {x, y} -> Map.put(acc, key, {:is_at, [trunc(x), trunc(y)]})
#         nil -> acc
#       end
#     end)
#   end
#
#   def find_shovel(instructions, letter \\ "SHOVEL", visited \\ %{}) do
#     found = Map.get(visited, letter)
#
#     if Map.has_key?(visited, letter) do
#       {found, visited}
#     else
#       # I want to avoid circular -> how ?
#       # # trying to add a map
#       # IO.inspect(letter, label: "letter")
#       # visited = Map.put(visited, letter, nil)
#       list = Map.get(instructions, letter) |> List.wrap()
#
#       case Enum.find_value(list, &find_position(&1, instructions, visited)) do
#         {{x, y}, visited} -> {{x, y}, Map.put(visited, letter, {:is_at, [trunc(x), trunc(y)]})}
#         {nil, visited} -> {nil, visited}
#       end
#     end
#   end
#
#   def find_position({atom, location}, instructions, visited) do
#     case atom do
#       :is_at ->
#         {is_at(location, instructions, visited), visited}
#
#       :from ->
#         from(location, instructions, visited)
#
#       :between ->
#         between(location, instructions, visited)
#
#       :reverse_between ->
#         reverse_between(location, instructions, visited)
#
#       :reverse_from ->
#         reverse_from(location, instructions, visited)
#     end
#   end
#
#   def reverse_from({source, [{x_func, x_move}, {y_func, y_move}]}, instructions, visited) do
#     case get_my_value(source, instructions, visited) do
#       {{x_source, y_source}, visited} ->
#         x_result = reverse_apply_move(x_func, x_source, x_move)
#         y_result = reverse_apply_move(y_func, y_source, y_move)
#         {{x_result, y_result}, visited}
#
#       reverse_from ->
#         if not is_nil(reverse_from) do
#           # IO.inspect(reverse_from, label: "reverse_from")
#         end
#
#         {nil, visited}
#     end
#   end
#
#   def reverse_apply_move("-", a, b), do: a + b
#   def reverse_apply_move("+", a, b), do: a - b
#
#   def reverse_between({point_a, point_b}, instructions, visited) do
#     with {{xa, ya}, visited} <- get_my_value(point_a, instructions, visited),
#          {{xb, yb}, visited} <- get_my_value(point_b, instructions, visited) do
#       x_result = 2 * xa - xb
#       y_result = 2 * ya - yb
#       {{x_result, y_result}, visited}
#     else
#       reverse_between ->
#         if not is_nil(reverse_between) do
#           # IO.inspect(reverse_between, label: "reverse_between")
#         end
#
#         {nil, visited}
#     end
#   end
#
#   def from({source, [{x_func, x_move}, {y_func, y_move}]}, instructions, visited) do
#     # {x_source, y_source} = get_my_value(source, instructions, visited)
#     # x_result = apply_move(x_func, x_source, x_move)
#     # y_result = apply_move(y_func, y_source, y_move)
#     # {x_result, y_result}
#
#     case get_my_value(source, instructions, visited) do
#       {{x_source, y_source}, visited} ->
#         x_result = apply_move(x_func, x_source, x_move)
#         y_result = apply_move(y_func, y_source, y_move)
#         {{x_result, y_result}, visited}
#
#       from ->
#         if not is_nil(from) do
#           # IO.inspect(from, label: "from")
#         end
#
#         {nil, visited}
#     end
#   end
#
#   def apply_move("+", a, b), do: a + b
#   def apply_move("-", a, b), do: a - b
#
#   def is_at([x, y], instructions, visited) do
#     {get_my_value(x, instructions, visited), get_my_value(y, instructions, visited)}
#   end
#
#   def between({point_a, point_b}, instructions, visited) do
#     with {{xa, ya}, visited} <- get_my_value(point_a, instructions, visited),
#          {{xb, yb}, visited} <- get_my_value(point_b, instructions, visited) do
#       x_result = (xa + xb) / 2
#       y_result = (ya + yb) / 2
#       {{x_result, y_result}, visited}
#     else
#       between ->
#         if not is_nil(between) do
#           # IO.inspect(between, label: "between")
#         end
#
#         {nil, visited}
#     end
#   end
#
#   # why do I mix returning an integer and returning find_shovel ?
#   # because is_at can be one letter, => NOT IT CANNOT
#   # => if it's "is at" => it's found !
#   def get_my_value(value, _, _) when is_integer(value), do: value
#   def get_my_value(value, instructions, visited), do: find_shovel(instructions, value, visited)
#
#   def parse(file \\ 7) do
#     Parser.read_file(file)
#     |> Enum.map(fn string ->
#       cond do
#         String.contains?(string, "is at") -> parse_string(:is_at, string)
#         String.contains?(string, "from") -> parse_string(:from, string)
#         String.contains?(string, "is between") -> parse_string(:between, string)
#       end
#     end)
#   end
#
#   def parse_part_two() do
#     first_instructions = parse()
#     reversed_instructions = Enum.flat_map(first_instructions, &reverse_instruction/1)
#
#     (first_instructions ++ reversed_instructions)
#     |> Enum.reduce(%{}, fn {a, b, c}, acc ->
#       default = [{a, c}]
#       Map.update(acc, b, default, fn current -> current ++ default end)
#     end)
#   end
#
#   def reverse_instruction({:between, point_a, {point_b, point_c}}) do
#     [
#       {:reverse_between, point_b, {point_a, point_c}},
#       {:reverse_between, point_c, {point_a, point_b}}
#     ]
#   end
#
#   def reverse_instruction({:from, point_a, {point_b, operation}}) do
#     # do I reverse operation now ?
#     [{:reverse_from, point_b, {point_a, operation}}]
#   end
#
#   def reverse_instruction(_), do: []
#
#   def parse_string(:is_at, string) do
#     [letter, number_string] = String.split(string, " is at ")
#     numbers = number_string |> String.split(",") |> Enum.map(&String.to_integer/1)
#     {:is_at, letter, numbers}
#   end
#
#   def parse_string(:from, string) do
#     [target, rest] = String.split(string, " is ")
#     [movement, source] = String.split(rest, " from ")
#
#     parse_movement =
#       movement
#       |> String.split(",")
#       |> Enum.map(fn string ->
#         {operation, number} = String.split_at(string, 1)
#
#         # function =
#         #   case operation do
#         #     "+" -> &Kernel.+/2
#         #     "-" -> &Kernel.-/2
#         #   end
#
#         {operation, String.to_integer(number)}
#       end)
#
#     {:from, target, {source, parse_movement}}
#   end
#
#   def parse_string(:between, string) do
#     [letter_between, rest] = String.split(string, " is between ")
#     [one, two] = String.split(rest, " and ")
#     {:between, letter_between, {one, two}}
#   end
# end
