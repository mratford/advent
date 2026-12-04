import aoc/input
import aoc/point.{type Point, Point}
import aoc/tools
import argv
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 3))
}

fn part_2() -> String {
  solve_2(input.load(2026, 3))
}

pub fn parse(input: String) -> Set(Point) {
  input
  |> point.string_to_grid
  |> dict.filter(fn(_, v) { v == "#" })
  |> dict.keys
  |> set.from_list
}

pub fn solve_1(input: String) -> String {
  input
  |> parse
  |> squares
  |> set.size
  |> int.to_string
}

pub fn solve_2(_input: String) -> String {
  "answer"
}

pub fn squares(trees: Set(Point)) -> Set(Set(Point)) {
  trees
  |> pairs_in_rows
  |> list.fold(set.new(), fn(acc, pair) {
    set.union(acc, get_squares(pair, trees))
  })
}

pub fn orthogonals(vector: Point) -> List(Point) {
  [Point(vector.y, -vector.x), Point(-vector.x, vector.y)]
}

pub fn get_squares(
  tree_pair: #(Point, Point),
  trees: Set(Point),
) -> Set(Set(Point)) {
  let #(tree_1, tree_2) = tree_pair
  let d = point.subtract(tree_2, tree_1)
  list.filter_map(orthogonals(d), fn(d_orth) {
    let square = [
      tree_1,
      tree_2,
      point.add(tree_1, d_orth),
      point.add(tree_2, d_orth),
    ]
    case list.all(square, set.contains(trees, _)) {
      True -> Ok(square |> set.from_list)
      False -> Error(Nil)
    }
  })
  |> set.from_list
}

pub fn pairs_in_rows(trees: Set(Point)) -> List(#(Point, Point)) {
  set.fold(trees, dict.new(), fn(acc, p) {
    dict.insert(acc, p.y, list.prepend(tools.get_default(acc, p.y, []), p))
  })
  |> dict.values
  |> list.flat_map(list.combination_pairs)
}
