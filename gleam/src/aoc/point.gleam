import aoc/parse
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

pub const n = Point(0, 1)

pub const e = Point(1, 0)

pub const s = Point(0, -1)

pub const w = Point(-1, 0)

pub type Point {
  Point(x: Int, y: Int)
}

pub fn new(x: Int, y: Int) -> Point {
  Point(x, y)
}

pub fn add(p1: Point, p2: Point) -> Point {
  Point(p1.x + p2.x, p1.y + p2.y)
}

pub fn subtract(p1: Point, p2: Point) -> Point {
  Point(p1.x - p2.x, p1.y - p2.y)
}

pub fn negate(p: Point) -> Point {
  Point(-p.x, -p.y)
}

pub fn multiply(p: Point, scalar: Int) -> Point {
  Point(scalar * p.x, scalar * p.y)
}

pub fn from_string(s: String) -> Result(Point, String) {
  s
  |> string.split(",")
  |> list.try_map(int.parse)
  |> fn(ints) {
    case ints {
      Ok([x, y]) -> Ok(Point(x, y))
      _ -> Error("Could not convert " <> s <> " to a Point")
    }
  }
}

pub fn to_string(p: Point) -> String {
  int.to_string(p.x) <> "," <> int.to_string(p.y)
}

pub fn string_to_grid(s: String) -> Dict(Point, String) {
  s
  |> parse.splitlines
  |> fn(lines) {
    list.zip(int.range(0, list.length(lines), [], list.prepend), lines)
  }
  |> list.flat_map(fn(ychars) {
    let #(y, chars) = ychars
    list.map(
      list.zip(
        int.range(string.length(chars) - 1, -1, [], list.prepend),
        string.to_graphemes(chars),
      ),
      fn(xchar) {
        let #(x, char) = xchar
        #(Point(x, y), char)
      },
    )
  })
  |> dict.from_list
}

pub fn neighbours(p: Point) -> List(Point) {
  list.map([n, e, s, w], add(p, _))
}
