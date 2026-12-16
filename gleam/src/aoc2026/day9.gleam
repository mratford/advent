import aoc/input
import aoc/point.{type Point}
import argv
import gleam/dict.{type Dict}
import gleam/io
import gleam/set.{type Set}

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 9))
}

fn part_2() -> String {
  solve_2(input.load(2026, 9))
}

pub fn solve_1(input: String) -> String {
  input
  |> point.string_to_grid
  |> find_traces
}

pub fn solve_2(_input: String) -> String {
  "answer"
}

pub fn find_traces(
  grid: Dict(Point, String),
) -> #(Dict(Point, List(Point)), Set(Point)) {
  let #(knowns, unknowns) = 
    grid
    |> dict.to_list
    |> initialise_loop(dict.new(), set.new())
  find_traces_loop(knowns, unknowns, unknowns)
}

pub fn initialise_loop(
  grid: List(#(Point, String)),
  knowns: Dict(Point, List(Point)),
  unknowns: Set(Point),
) -> #(Dict(Point, List(Point)), Set(Point)) {
  case grid {
    [] -> #(knowns, unknowns)
    [#(p, c), ..rest] ->
      case c {
        "." -> initialise_loop(rest, knowns, set.insert(unknowns, p))
        _ ->
          initialise_loop(
            rest,
            dict.insert(knowns, p, case c {
              "|" -> [point.s, point.n]
              "-" -> [point.w, point.e]
              "F" -> [point.s, point.e]
              "7" -> [point.w, point.s]
              "L" -> [point.n, point.e]
              "J" -> [point.w, point.n]
              _ -> []
            }),
            unknowns,
          )
      }
  }
}

pub fn find_traces_loop( 
  knowns: Dict(Point, List(Point)),

