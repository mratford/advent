import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

pub fn splitlines(chars: String) -> List(String) {
  chars
  |> string.trim
  |> string.split("\n")
  |> list.map(string.trim)
}

pub fn numbers(input: String) -> List(Int) {
  numbers_loop(string.to_graphemes(input), [], None)
}

pub fn numbers_loop(
  chars: List(String),
  numbers: List(Int),
  number: Option(Int),
) -> List(Int) {
  case chars, number {
    [], None -> numbers |> list.reverse
    [], Some(x) -> numbers |> list.prepend(x) |> list.reverse
    [x, ..xs], _ ->
      case int.parse(x), number {
        Ok(i), Some(n) -> numbers_loop(xs, numbers, Some(n * 10 + i))
        Ok(i), None -> numbers_loop(xs, numbers, Some(i))
        Error(_), Some(n) -> numbers_loop(xs, list.prepend(numbers, n), None)
        Error(_), None -> numbers_loop(xs, numbers, None)
      }
  }
}
