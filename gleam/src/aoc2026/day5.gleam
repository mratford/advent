import aoc/input
import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 5))
}

fn part_2() -> String {
  solve_2(input.load(2026, 5))
}

pub fn solve_1(input: String) -> String {
  input
  |> parse
  |> possible_numbers(3)
  |> set.to_list
  |> int.sum
  |> int.to_string
}

pub fn solve_2(input: String) -> String {
  input
  |> parse
  |> list.map(restrict_to_four_digits)
  |> possible_numbers(10_000)
  |> set.to_list
  |> int.sum
  |> int.to_string
}

fn deffo_int(x: String) -> Int {
  case int.parse(x) {
    Ok(y) -> y
    _ -> panic as { x <> " isn't an Int!" }
  }
}

pub fn parse_button(button: String) -> fn(Int) -> Int {
  let button = button |> string.drop_start(1) |> string.drop_end(1)
  case string.split(button, "->") {
    [x, y] -> fn(i) { int.to_string(i) |> string.replace(x, y) |> deffo_int }
    _ ->
      case button {
        "*" <> x -> fn(i) { i * deffo_int(x) }
        "/" <> x -> fn(i) { i / deffo_int(x) }
        "oct" -> fn(i) { i |> int.to_base8 |> deffo_int }
        "bksp" -> fn(i) { i / 10 }
        x -> fn(i) { i * 10 + deffo_int(x) }
      }
  }
}

pub fn parse(input: String) -> List(fn(Int) -> Int) {
  input
  |> string.trim
  |> string.split(" ")
  |> list.map(parse_button)
}

pub fn possible_numbers(
  buttons: List(fn(Int) -> Int),
  presses: Int,
) -> Set(Int) {
  possible_numbers_loop(
    buttons,
    presses,
    set.from_list([0]),
    set.from_list([0]),
  )
}

fn possible_numbers_loop(
  buttons: List(fn(Int) -> Int),
  presses: Int,
  pressed: Set(Int),
  queue: Set(Int),
) -> Set(Int) {
  case { presses == 0 } || { set.size(queue) == 0 } {
    True -> pressed
    _ -> {
      let pressed_this_round =
        queue
        |> set.map(fn(value) { list.map(buttons, fn(button) { button(value) }) })
        |> set.fold(set.new(), fn(acc, x) { set.union(acc, set.from_list(x)) })
      possible_numbers_loop(
        buttons,
        presses - 1,
        set.union(pressed, pressed_this_round),
        set.difference(pressed_this_round, pressed),
      )
    }
  }
}

pub fn restrict_to_four_digits(f: fn(Int) -> Int) -> fn(Int) -> Int {
  fn(x) {
    let y = f(x)
    case y > 9999 {
      True -> x
      False -> y
    }
  }
}
