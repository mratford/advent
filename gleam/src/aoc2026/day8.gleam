import argv
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1()
}

fn part_2() -> String {
  solve_2()
}

pub fn solve_1() -> String {
  password("thbdfwsv", 1458, 16)
}

pub fn solve_2() -> String {
  password("thbdfwsv", 100_000_000_001_458, 16)
}

pub fn triangular_root(x: Float) -> Float {
  x
  |> float.multiply(8.0)
  |> float.add(1.0)
  |> float.square_root
  |> result.unwrap(0.0)
  |> float.subtract(1.0)
  |> float.divide(2.0)
  |> result.unwrap(0.0)
}

pub fn reverse_pos(x: Int) -> Int {
  let x = int.to_float(x)
  let t = float.ceiling(triangular_root(x))
  let r_pos =
    t
    |> float.add(1.0)
    |> float.multiply(t)
    |> float.divide(2.0)
    |> result.unwrap(0.0)
    |> float.subtract(x)
  t
  |> float.add(r_pos)
  |> float.truncate
}

pub fn original_position(x: Int, n: Int) -> Int {
  case x <= n {
    True -> x
    False -> original_position(reverse_pos(x - n), n)
  }
}

pub fn original_character(seed: String, x: Int) -> String {
  let i = original_position(x, string.length(seed))
  string.drop_start(seed, i - 1) |> string.first |> result.unwrap("X")
}

pub fn password(seed: String, start: Int, length: Int) -> String {
  int.range(start, start + length, [], fn(acc, x) {
    list.prepend(acc, original_character(seed, x))
  })
  |> list.reverse
  |> string.join("")
}
