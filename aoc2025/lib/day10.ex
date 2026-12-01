defmodule Day10 do
  require Integer
  def file, do: Parser.read_file(10)
  def test, do: Parser.read_file("test")

  def parse(input) do
    input
    |> Enum.map(fn string ->
      {joltage, [light_diagram | buttons]} = string |> String.split(" ") |> List.pop_at(-1)

      binary_light = convert_light_to_binray(light_diagram)

      null_binary = binary_light |> Enum.map(fn _ -> 0 end)

      binary_buttons = Enum.map(buttons, &convert_button_to_binary(&1, null_binary))

      %{
        diagram: binary_light,
        buttons: binary_buttons,
        joltage: convert_joltage(joltage),
        initial_state: null_binary
      }
    end)
  end

  def part_one(input \\ test()) do
    input
    |> parse()
    |> Enum.map(&determine_number_button_to_press/1)
    |> Enum.sum()
  end

  def convert_joltage(string) do
    string
    |> String.trim("{")
    |> String.trim("}")
    |> String.split(",")
    |> Enum.map(&String.to_integer/1)
  end

  def convert_light_to_binray(light_diagram) do
    light_diagram
    |> String.graphemes()
    |> Enum.reduce([], fn
      ".", acc -> [0 | acc]
      "#", acc -> [1 | acc]
      _, acc -> acc
    end)
    |> Enum.reverse()
  end

  def convert_button_to_binary(button, null_binary) do
    nb_list =
      button
      |> String.graphemes()
      |> Enum.reduce([], fn maybe_number, acc ->
        case Integer.parse(maybe_number) do
          :error -> acc
          {nb, ""} -> [nb | acc]
        end
      end)
      |> Enum.reverse()

    Enum.reduce(nb_list, null_binary, fn number, binary -> List.replace_at(binary, number, 1) end)
  end

  def determine_number_button_to_press(line, combination \\ 1) do
    case find_button_to_press(line, combination) do
      {nb, :found} -> nb
      _ -> determine_number_button_to_press(line, combination + 1)
    end
  end

  def find_button_to_press(
        %{diagram: diagram, buttons: buttons, initial_state: initial_state},
        nb_button
      ) do
    combinations = buttons |> Combination.combine(nb_button)

    Enum.reduce_while(combinations, diagram, fn combination, acc ->
      result = press_buttons(initial_state, combination)

      if result == acc do
        {:halt, {nb_button, :found}}
      else
        {:cont, acc}
      end
    end)
  end

  def press_buttons(diagram, []), do: diagram

  def press_buttons(diagram, [button | rest]) do
    Enum.zip(diagram, button)
    |> Enum.map(fn
      {0, 0} -> 0
      {1, 1} -> 0
      _ -> 1
    end)
    |> press_buttons(rest)
  end

  def find_joltage_button(%{joltage: joltage, buttons: buttons, initial_state: initial_state}) do
    possibility = determine_possible_multiplier(buttons, joltage)

    Enum.reduce(possibility, [initial_state], fn {button, max_multiplyer}, acc ->
      to_add = Enum.map(0..max_multiplyer, &multiply(&1, button))

      acc
      |> Enum.reduce(acc, fn current_joltage, acc2 ->
        possible =
          to_add
          |> Enum.map(fn to_add ->
            Enum.zip_with(to_add, current_joltage, fn a, b -> a + b end)
          end)
          |> Enum.reject(&above_joltage?(&1, joltage))

        possible ++ acc2
      end)
    end)
  end

  def above_joltage?(tentative, joltage) do
    !Enum.zip_reduce(joltage, tentative, true, fn a, b, acc -> a >= b and acc end)
  end

  def multiply(multiplier, button) do
    Enum.map(button, fn
      0 -> 0
      1 -> multiplier
    end)
  end

  def determine_possible_multiplier(buttons, joltage) do
    multipliers = Enum.map(buttons, &find_max_multipler(&1, joltage))
    Enum.zip(buttons, multipliers)
  end

  def find_max_multipler(button, joltage) do
    Enum.zip(button, joltage)
    |> Enum.reduce([], fn
      {0, _}, acc -> acc
      {a, b}, acc -> [a * b | acc]
    end)
    |> Enum.min()
  end

  def combinaisons(nb_digits, max) do
    real_max =
      Enum.map(1..nb_digits, fn _ -> max end)
      |> Enum.join()
      |> String.to_integer()

    Enum.reduce(0..real_max, [], fn number, acc ->
      list = number |> Integer.digits()

      if Enum.sum(list) > max do
        acc
      else
        length = length(list)

        if length < nb_digits do
          nb_0_to_aad = nb_digits - length
          zeros = Enum.map(1..nb_0_to_aad, fn _ -> 0 end)
          [zeros ++ list | acc]
        else
          [list | acc]
        end
      end
    end)
  end
end
