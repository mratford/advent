import aoc/input
import aoc/parse
import aoc/tools
import argv
import gleam/dict
import gleam/int
import gleam/io
import gleam/list

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 1))
}

fn part_2() -> String {
  solve_2(input.load(2026, 1))
}

pub fn solve_1(input: String) -> String {
  input
  |> parse.numbers
  |> tools.counter
  |> tools.top_n(3)
  |> dict.keys
  |> list.fold(1, int.multiply)
  |> int.to_string
}

pub fn solve_2(input: String) -> String {
  input
  |> parse.numbers
  |> tools.counter
  |> tools.bottom_n(3)
  |> dict.keys
  |> list.fold(1, int.multiply)
  |> int.to_string
}
