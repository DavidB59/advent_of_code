defmodule Day8 do
  def part_one do
    params = parse()
    long_enough = params.start + params.length
    starting_length = String.length(params.seed)
    result = extend_seed(params.seed, long_enough, starting_length, params)

    String.slice(result, params.start - 1, params.length)
  end

  def part_two do
    params = parse("test")
    # long_enough = params.start + params.length
    starting_length = String.length(params.seed)
    string = extend_seed(params.seed, 100_000_000_000, starting_length, params)
    # start_at = params.start - removed_letter_count
    # string

    10..100
    |> Enum.map(fn start ->
      String.slice(string, start - 1, params.length)
    end)

    # IO.inspect(result, label: "result")
    #
    ## password = char_at(start), char_at(start + 1), ..., char_at(start + length - 1)
    # String.slice(result, start_at, params.length)
    # password(result, 60, 8)
  end

  def password(string, start, length) do
    finish = start + length - 1

    start..finish
    |> Enum.reduce("", fn index, acc ->
      # IO.inspect(string)
      IO.inspect(index)
      IO.inspect(acc)
      acc <> String.at(string, index)
    end)
  end

  def extend_seed(string, long_enough, current_length, params, step \\ 1)

  def extend_seed(string, _long_enough, _current_length, _, 100), do: string

  def extend_seed(string, long_enough, current_length, params, step) do
    if current_length > long_enough do
      string
    else
      # always remove first characters since we start one letter ahead
      # <<_first::bytes-size(1)>> <> rest = string
      # now take the x first characters from initial string with x = current step
      {_, take_from} = String.split_at(string, step - 1)
      <<match::bytes-size(^step)>> <> _ = take_from
      to_add = String.reverse(match)

      # add the x first characters to the rest
      new_string = string <> to_add
      new_length = current_length + step
      new_step = step + 1

      extend_seed(new_string, long_enough, new_length, params, new_step)
    end
  end

  def parse(file \\ 8) do
    file
    |> Parser.read_file()
    |> Map.new(fn
      "Seed: " <> seed -> {:seed, seed}
      "Password start: " <> start -> {:start, start |> String.to_integer()}
      "Password length: " <> length -> {:length, length |> String.to_integer()}
    end)
    |> IO.inspect()

    # |> List.first()
    # |> String.graphemes()
  end
end
