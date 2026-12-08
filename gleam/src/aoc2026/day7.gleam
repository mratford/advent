import aoc/input
import aoc/parse
import aoc/point.{type Point}
import argv
import gleam/dict.{type Dict}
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
  solve_1(input.load(2026, 7))
}

fn part_2() -> String {
  solve_2(input.load(2026, 7))
}

pub fn solve_1(data: String) -> String {
  data
  |> parse_data
  |> get_location("SHOVEL")
  |> point.to_string
}

pub fn solve_2(_input: String) -> String {
  "answer"
}

pub type Instruction {
  Location(coordinates: Point)
  Between(a: String, b: String)
  From(vector: Point, from: String)
}

pub fn parse_point(s: String) -> Point {
  case point.from_string(s) {
    Ok(p) -> p
    Error(_) -> panic as { s <> " could not be parsed as a point" }
  }
}

pub fn string_to_instruction(s: String) -> #(String, Instruction) {
  case s |> string.trim |> string.split(" ") {
    [x, "is", "at", p] -> #(x, Location(parse_point(p)))
    [x, "is", "between", a, "and", b] -> #(x, Between(a, b))
    [x, "is", v, "from", y] -> #(
      x,
      From(v |> string.replace("+", "") |> parse_point, y),
    )
    _ -> panic as { s <> " could not be parsed" }
  }
}

pub fn parse_data(data: String) -> Dict(String, Instruction) {
  data
  |> parse.splitlines
  |> list.map(string_to_instruction)
  |> dict.from_list
}

pub fn get_location(
  instructions: Dict(String, Instruction),
  name: String,
) -> Point {
  case dict.get(instructions, name) {
    Ok(Location(p)) -> p
    Ok(Between(a, b)) -> {
      let pa = get_location(instructions, a)
      let pb = get_location(instructions, b)
      point.new(pa.x + { pb.x - pa.x } / 2, pa.y + { pb.y - pa.y } / 2)
    }
    Ok(From(vector, from)) ->
      point.add(vector, get_location(instructions, from))
    Error(_) -> panic as { name <> " not in instructions" }
  }
}
