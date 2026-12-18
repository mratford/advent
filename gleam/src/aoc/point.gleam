import aoc/parse
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/order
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

pub fn get_x(p: Point) -> Int {
  p.x
}

pub fn get_y(p: Point) -> Int {
  p.y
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

pub fn grid_to_string(
  grid: Dict(Point, a),
  f: fn(a) -> String,
  empty_square: String,
) -> String {
  case dict.size(grid) {
    0 -> ""
    _ -> {
      let xs = dict.map_values(grid, fn(p, _) { p.x }) |> dict.values
      let ys = dict.map_values(grid, fn(p, _) { p.y }) |> dict.values
      let assert Ok(min_x) = list.max(xs, order.reverse(int.compare))
      let assert Ok(max_x) = list.max(xs, int.compare)
      let assert Ok(min_y) = list.max(ys, order.reverse(int.compare))
      let assert Ok(max_y) = list.max(ys, int.compare)
      int.range(min_y, max_y + 1, [], fn(acc, y) {
        list.prepend(
          acc,
          int.range(min_x, max_x + 1, "", fn(row, x) {
            case dict.get(grid, Point(x, y)) {
              Ok(square) -> row <> f(square)
              Error(_) -> row <> empty_square
            }
          }),
        )
      })
      |> string.join("\n")
    }
  }
}

pub fn neighbours(p: Point) -> List(Point) {
  list.map([n, e, s, w], add(p, _))
}
