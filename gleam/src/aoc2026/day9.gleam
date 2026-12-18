import aoc/input
import aoc/point.{type Point, Point}
import aoc/tools
import aoc/uque.{type Uque}
import argv
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set.{type Set}

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 9))
}

fn part_2() -> String {
  solve_2(input.load(2026, 9))
}

pub fn solve_1(input: String) -> String {
  let grid = point.string_to_grid(input)
  let #(traces, _) = find_traces(grid)
  // io.println(point.grid_to_string(
  //   traces,
  //   fn(p) { tools.get_default(reverse_traces(), p, ".") },
  //   ".",
  // ))
  let corner = top_left(grid)
  dict.map_values(traces, fn(location, outlets) {
    microseconds(outlets) * position_factor(corner, location)
  })
  |> dict.values
  |> int.sum
  |> int.to_string
}

pub fn solve_2(_input: String) -> String {
  "answer"
}

pub fn top_left(grid: Dict(Point, String)) -> Point {
  Point(
    0,
    grid
      |> dict.keys
      |> list.map(fn(p) { p.x })
      |> list.max(int.compare)
      |> result.unwrap(0),
  )
}

pub fn position_factor(corner: Point, p: Point) -> Int {
  1
  + int.absolute_value(corner.y - p.y)
  + { 1000 * int.absolute_value(corner.x - p.x) }
}

pub fn traces() -> Dict(String, Set(Point)) {
  dict.from_list([
    #("|", [point.s, point.n]),
    #("-", [point.w, point.e]),
    #("F", [point.s, point.e]),
    #("7", [point.w, point.s]),
    #("L", [point.n, point.e]),
    #("J", [point.w, point.n]),
  ])
  |> dict.map_values(fn(_, v) { set.from_list(v) })
}

pub fn reverse_traces() -> Dict(Set(Point), String) {
  traces()
  |> dict.to_list
  |> list.map(fn(x) {
    let #(trace, outlets) = x
    #(outlets, trace)
  })
  |> dict.from_list
}

pub fn microseconds(outlets: Set(Point)) -> Int {
  case tools.get_default(reverse_traces(), outlets, "#") {
    "|" -> 2
    "-" -> 3
    "F" -> 5
    "7" -> 7
    "L" -> 11
    "J" -> 13
    _ -> 0
  }
}

pub fn find_traces(
  grid: Dict(Point, String),
) -> #(Dict(Point, Set(Point)), Set(Point)) {
  let #(knowns, unknowns) =
    grid
    |> dict.to_list
    |> initialise_loop(dict.new(), set.new())
  find_traces_loop(knowns, unknowns, set.fold(unknowns, uque.new(), uque.push))
}

pub fn initialise_loop(
  grid: List(#(Point, String)),
  knowns: Dict(Point, Set(Point)),
  unknowns: Set(Point),
) -> #(Dict(Point, Set(Point)), Set(Point)) {
  case grid {
    [] -> #(knowns, unknowns)
    [#(p, c), ..rest] ->
      case c {
        "." -> initialise_loop(rest, knowns, set.insert(unknowns, p))
        _ ->
          initialise_loop(
            rest,
            dict.insert(knowns, p, tools.get_default(traces(), c, set.new())),
            unknowns,
          )
      }
  }
}

pub fn queue_with_neighbours(
  queue: Uque(Point),
  x: Point,
  possible_neighbours: Set(Point),
) -> Uque(Point) {
  list.fold(
    list.filter(point.neighbours(x), set.contains(possible_neighbours, _)),
    queue,
    uque.push,
  )
}

pub fn find_traces_loop(
  knowns: Dict(Point, Set(Point)),
  unknowns: Set(Point),
  queue: Uque(Point),
) -> #(Dict(Point, Set(Point)), Set(Point)) {
  case uque.pop(queue) {
    Error(_) -> #(knowns, unknowns)
    Ok(#(x, new_queue)) -> {
      let neighbours = point.neighbours(x)
      let known_neighbours = dict.take(knowns, neighbours)
      let unknown_neighbour_directions =
        set.intersection(set.from_list(neighbours), unknowns)
        |> set.map(point.subtract(_, x))
      let known_outlets =
        dict.filter(known_neighbours, fn(nbr, nbr_outlets) {
          set.contains(nbr_outlets, point.subtract(x, nbr))
        })
        |> dict.map_values(fn(nbr, _) { point.subtract(nbr, x) })
        |> dict.values
        |> set.from_list
      let possible_outlets =
        set.union(known_outlets, unknown_neighbour_directions)

      case
        dict.size(known_neighbours),
        set.size(known_outlets),
        set.size(possible_outlets)
      {
        // Defined trace
        _, 2, _ ->
          find_traces_loop(
            dict.insert(knowns, x, known_outlets),
            set.delete(unknowns, x),
            queue_with_neighbours(new_queue, x, unknowns),
          )
        // Only option - it definitely isn't an obstruction
        _, _, 2 ->
          find_traces_loop(
            dict.insert(knowns, x, possible_outlets),
            set.delete(unknowns, x),
            queue_with_neighbours(new_queue, x, unknowns),
          )
        _, _, _ -> find_traces_loop(knowns, unknowns, new_queue)
      }
    }
  }
}
