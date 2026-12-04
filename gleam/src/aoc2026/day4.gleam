import aoc/input
import aoc/parse
import aoc/tools
import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 4))
}

fn part_2() -> String {
  solve_2(input.load(2026, 4))
}

pub fn solve_1(input: String) -> String {
  input
  |> parse.splitlines
  |> list.map(minimum_instructions)
  |> int.sum
  |> int.to_string
}

pub fn solve_2(input: String) -> String {
  input
  |> parse.splitlines
  |> string.join("")
  |> minimum_instructions
  |> int.to_string
}

pub fn match(pair: #(List(String), List(String))) -> Bool {
  case pair {
    #([], _) -> True
    #(_, []) -> True
    #(["?", ..xs], [_, ..ys]) -> match(#(xs, ys))
    #([_, ..xs], ["?", ..ys]) -> match(#(xs, ys))
    #([x, ..xs], [y, ..ys]) -> x == y && match(#(xs, ys))
  }
}

pub fn all_match(parts: List(List(String))) -> Bool {
  case list.all(parts, fn(x) { x == [] }) {
    True -> True
    False -> {
      case
        parts
        |> list.flat_map(list.take(_, 1))
        |> set.from_list()
        |> set.delete("?")
        |> set.size
        |> fn(x) { x < 2 }
      {
        True -> all_match(list.map(parts, list.drop(_, 1)))
        False -> False
      }
    }
  }
}

pub fn minimum_instructions(line: String) -> Int {
  minimum_instructions_loop(line, 1)
}

fn minimum_instructions_loop(line: String, n: Int) {
  case string.length(line) == n {
    True -> n
    False -> {
      case
        line
        |> string.to_graphemes
        |> tools.batched(n)
        |> all_match
      {
        True -> n
        False -> minimum_instructions_loop(line, n + 1)
      }
    }
  }
}
