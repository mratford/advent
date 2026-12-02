import aoc/input
import aoc/tools
import argv
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 2))
}

fn part_2() -> String {
  solve_2(input.load(2026, 2))
}

pub fn solve_1(input: String) -> String {
  total_distance(input, "r", colour_distance)
  |> int.to_string
}

pub fn solve_2(input: String) -> String {
  input
  |> string.to_graphemes
  |> tools.counter
  |> long_distance("r", _)
  |> int.to_string
}

pub fn colour_to_int(colour: String) -> Int {
  case colour {
    "r" -> 0
    "o" -> 1
    "y" -> 2
    "g" -> 3
    "b" -> 4
    "v" -> 5
    _ -> panic as { colour <> " is an invalid colour" }
  }
}

pub fn colour_distance(from: String, to: String) -> Int {
  let assert Ok(n) = {
    let a = colour_to_int(from)
    let b = colour_to_int(to)
    int.modulo(b - a, 6)
  }
    as "This is impossible"
  case n {
    0 -> 6
    x -> x
  }
}

pub fn total_distance(
  program: String,
  waypoint: String,
  distance_function: fn(String, String) -> Int,
) -> Int {
  total_distance_loop(
    string.to_graphemes(program),
    waypoint,
    distance_function,
    0,
  )
}

pub fn total_distance_loop(
  program: List(String),
  waypoint: String,
  distance_function: fn(String, String) -> Int,
  acc: Int,
) -> Int {
  case program {
    [] -> acc
    [head, ..tail] ->
      total_distance_loop(
        tail,
        head,
        distance_function,
        acc + distance_function(waypoint, head),
      )
  }
}

pub fn next_waypoint(
  waypoint: String,
  counter: Dict(String, Int),
) -> Result(String, Nil) {
  counter
  |> dict.filter(fn(_, v) { v != 0 })
  |> dict.keys()
  |> list.max(fn(a, b) {
    int.compare(colour_distance(waypoint, a), colour_distance(waypoint, b))
  })
}

pub fn long_distance(waypoint: String, counter: Dict(String, Int)) -> Int {
  case next_waypoint(waypoint, counter) {
    Ok(w) -> {
      let assert Ok(n) = dict.get(counter, w)
      colour_distance(waypoint, w)
      + { 6 * { n - 1 } }
      + long_distance(w, dict.insert(counter, w, 0))
    }
    Error(_) -> 0
  }
}
