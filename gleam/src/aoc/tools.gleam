import gleam/dict.{type Dict}
import gleam/int
import gleam/list

pub fn product(xs: List(a), ys: List(b)) -> List(#(a, b)) {
  xs
  |> list.flat_map(fn(x) { list.map(ys, fn(y) { #(x, y) }) })
}

pub fn get_default(d: Dict(a, b), key: a, default: b) -> b {
  case dict.get(d, key) {
    Ok(value) -> value
    Error(_) -> default
  }
}

pub fn counter(xs: List(a)) -> Dict(a, Int) {
  counter_loop(xs, dict.new())
}

pub fn counter_loop(xs: List(a), acc: Dict(a, Int)) -> Dict(a, Int) {
  case xs {
    [] -> acc
    [head, ..tail] ->
      counter_loop(tail, dict.insert(acc, head, get_default(acc, head, 0) + 1))
  }
}

pub fn top_n(counter: Dict(a, Int), n: Int) -> Dict(a, Int) {
  counter
  |> dict.to_list
  |> list.sort(fn(x, y) { int.compare(y.1, x.1) })
  |> list.take(n)
  |> dict.from_list
}

pub fn bottom_n(counter: Dict(a, Int), n: Int) -> Dict(a, Int) {
  counter
  |> dict.to_list
  |> list.sort(fn(x, y) { int.compare(x.1, y.1) })
  |> list.take(n)
  |> dict.from_list
}

pub fn enumerate(xs: List(a)) -> List(#(Int, a)) {
  list.zip(int.range(list.length(xs) - 1, -1, [], list.prepend), xs)
}

pub fn batched(xs: List(a), n: Int) -> List(List(a)) {
  batched_loop(xs, [], n)
}

fn batched_loop(xs: List(a), acc: List(List(a)), n: Int) {
  case xs {
    [] -> list.reverse(acc)
    _ -> batched_loop(list.drop(xs, n), list.prepend(acc, list.take(xs, n)), n)
  }
}

