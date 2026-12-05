import aoc/input
import argv
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/pair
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
  |> find_stable_set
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
  possible_numbers_cached(buttons, presses, 0, dict.new())
  |> pair.first
}

fn possible_numbers_cached(
  buttons: List(fn(Int) -> Int),
  presses: Int,
  from_value: Int,
  cache: Dict(#(Int, Int), Set(Int)),
) -> #(Set(Int), Dict(#(Int, Int), Set(Int))) {
  case presses {
    0 -> #(set.new(), cache)
    _ -> {
      case dict.get(cache, #(presses, from_value)) {
        Ok(ns) -> #(ns, cache)
        _ -> {
          let #(fold_set, fold_cache) =
            list.fold(
              buttons,
              #(set.new(), cache),
              fn(
                acc: #(Set(Int), Dict(#(Int, Int), Set(Int))),
                button: fn(Int) -> Int,
              ) -> #(Set(Int), Dict(#(Int, Int), Set(Int))) {
                let #(acc_set, acc_cache) = acc
                let new_value = button(from_value)
                let #(recur_set, recur_cache) =
                  possible_numbers_cached(
                    buttons,
                    presses - 1,
                    new_value,
                    acc_cache,
                  )
                #(
                  set.insert(set.union(recur_set, acc_set), new_value),
                  recur_cache,
                )
              },
            )
          #(fold_set, dict.insert(fold_cache, #(presses, from_value), fold_set))
        }
      }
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

pub fn find_stable_set(buttons: List(fn(Int) -> Int)) -> Set(Int) {
  find_stable_set_loop(buttons, 1, set.new(), dict.new())
}

fn find_stable_set_loop(
  buttons: List(fn(Int) -> Int),
  presses: Int,
  found: Set(Int),
  cache: Dict(#(Int, Int), Set(Int)),
) -> Set(Int) {
  let #(newly_found, new_cache) =
    possible_numbers_cached(buttons, presses, 0, cache)
  case set.is_subset(newly_found, found) {
    True -> found
    False ->
      find_stable_set_loop(
        buttons,
        presses + 1,
        set.union(found, newly_found),
        new_cache,
      )
  }
}
