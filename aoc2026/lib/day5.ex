defmodule Day5 do
  @table_name :day5_cache

  def part_one do
    parse()
    |> apply_x_times(3)
    |> List.flatten()
    |> Enum.uniq()
    |> Enum.sum()
  end

  def part_two() do
    create_ets_cache_table()

    parse()
    |> with_cache()
    |> List.flatten()
    |> Enum.uniq()
    |> Enum.sum()
  end

  def parse(file \\ 5) do
    Parser.read_file(file)
    |> List.first()
    |> String.split()
    |> Enum.map(fn instructions ->
      instructions
      |> String.trim("[")
      |> String.trim("]")
      |> convert_instructions()
    end)
  end

  def apply_x_times(instructions, max, current_value \\ 0, count \\ 0)
  def apply_x_times(_, count, value, count), do: value

  def apply_x_times(instructions, max, current_value, count) do
    instructions
    |> Enum.map(fn instruction ->
      new_value = apply_instruction(instruction, current_value)
      apply_x_times(instructions, max, new_value, count + 1)
    end)
  end

  def with_cache(instructions, current_value \\ 0, count \\ 0)

  def with_cache(instructions, current_value, count) do
    instructions
    |> Enum.map(fn instruction ->
      new_value = apply_instruction(instruction, current_value)

      with false <- new_value > 9999,
           new? = :ets.insert_new(@table_name, {new_value, new_value}),
           true <- new? do
        with_cache(instructions, new_value, count + 1)
      else
        _ -> current_value
      end
    end)
  end

  def convert_instructions("*" <> number), do: {:multiply, String.to_integer(number)}
  def convert_instructions("/" <> number), do: {:divide, String.to_integer(number)}
  def convert_instructions("oct"), do: :oct
  def convert_instructions("bksp"), do: :bksp

  def convert_instructions(value) do
    case String.split(value, "->") do
      [number] -> {:append, String.to_integer(number)}
      [first, second] -> {:replace, {first, second}}
    end
  end

  def apply_instruction({:divide, divisor}, number), do: div(number, divisor)
  def apply_instruction({:multiply, multiplier}, number), do: number * multiplier
  def apply_instruction({:append, to_append}, 0), do: to_append

  def apply_instruction({:append, to_append}, number) do
    "#{number}#{to_append}" |> String.to_integer()
  end

  def apply_instruction({:replace, {from, to}}, number) do
    number |> Integer.to_string() |> String.replace(from, to) |> String.to_integer()
  end

  def apply_instruction(:oct, number) do
    number |> Integer.digits(8) |> Enum.join() |> String.to_integer()
  end

  def apply_instruction(:bksp, number) do
    # might be slow
    removed =
      number
      |> Integer.digits()
      |> Enum.reverse()
      |> tl()
      |> Enum.reverse()
      |> List.first()

    if is_nil(removed), do: 0, else: removed
  end

  def create_ets_cache_table do
    case :ets.whereis(@table_name) do
      :undefined ->
        :ets.new(@table_name, [:set, :named_table])

      _ ->
        :ets.delete(@table_name)
        :ets.new(@table_name, [:set, :named_table])
    end
  end
end
