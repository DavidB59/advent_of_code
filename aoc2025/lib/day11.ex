defmodule Day11 do
  require Integer
  def file, do: Parser.read_file(11)
  def test, do: Parser.read_file("test")

  def parse(input) do
    input
    |> Enum.reduce(Graph.new(), fn
      "", graph ->
        graph

      string, graph ->
        [begining, outputs] = String.split(string, ": ")

        outputs
        |> String.split(" ")
        |> Enum.reduce(graph, fn output, acc ->
          Graph.add_edge(acc, begining, output)
        end)
    end)
  end

  def part_one(input \\ test()) do
    input
    |> parse()
    |> Graph.get_paths("you", "out")
    |> Enum.count()
  end

  def part_two(input \\ test()) do
    # graph =
    input
    |> parse_to_map()
    |> find_path("svr", "out", %{"svr" => nil})
  end

  def find_path(_map, start, start, _path), do: start

  def find_path(map, start, finish, path) do
    outputs = Map.get(map, start)

    if is_nil(outputs) do
      :no_path
    else
      Enum.reduce(outputs, %{}, fn output, acc ->
        res = find_path(map, output, finish, Map.put(path, start, output))
        Map.update(acc, start, [res], fn a -> [res | a] end)
      end)
    end
  end

  def parse_to_map(input) do
    input
    |> Enum.reduce(%{}, fn
      "", map ->
        map

      string, map ->
        [begining, outputs] = String.split(string, ": ")

        outputs
        |> String.split(" ")
        |> Enum.reduce(map, fn output, acc ->
          acc |> Map.update(begining, [output], fn current -> [output | current] end)
        end)
    end)
  end
end
