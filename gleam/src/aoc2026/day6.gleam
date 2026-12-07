import aoc/input
import aoc/parse
import aoc/tools
import argv
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/pair
import gleam/result
import gleam/set.{type Set}

pub type Graph =
  Dict(Int, Set(Int))

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2026, 6))
}

fn part_2() -> String {
  solve_2(input.load(2026, 6))
}

pub fn solve_1(input: String) -> String {
  input
  |> parse_data
  |> find_middle_node
  |> int.to_string
}

pub fn solve_2(_input: String) -> String {
  "answer"
}

pub fn parse_data(data: String) -> Graph {
  data
  |> parse.splitlines
  |> list.map(parse.numbers)
  |> list.fold(dict.new(), fn(acc, ns) {
    case ns {
      [x, ..xs] ->
        list.fold(xs, acc, fn(inner_acc, a) {
          inner_acc
          |> dict.insert(
            x,
            tools.get_default(inner_acc, x, set.new()) |> set.insert(a),
          )
          |> dict.insert(
            a,
            tools.get_default(inner_acc, a, set.new()) |> set.insert(x),
          )
        })
      _ -> acc
    }
  })
}

pub fn find_middle_node(graph: Graph) -> Int {
  // find the node with four edges that is furthest from any node with three
  // or fewer edges
  graph
  |> distances_to_edge
  |> dict.to_list
  |> list.max(fn(a, b) { int.compare(a.1, b.1) })
  |> result.unwrap(#(-1, -1))
  |> pair.first
}

pub fn distances_to_edge(graph: Graph) -> Dict(Int, Int) {
  let edges =
    graph
    |> dict.filter(fn(_, v) { set.size(v) < 4 })
    |> dict.keys
    |> set.from_list
  distances_to_edge_loop(graph, dict.new(), edges, 0)
}

pub fn distances_to_edge_loop(
  graph: Graph,
  distances: Dict(Int, Int),
  queue: Set(Int),
  distance: Int,
) -> Dict(Int, Int) {
  case set.size(queue) {
    0 -> distances
    _ -> {
      let new_distances =
        queue
        |> set.fold(distances, fn(acc, x) { dict.insert(acc, x, distance) })
      let neighbours =
        queue
        |> set.map(tools.get_default(graph, _, set.new()))
        |> set.fold(set.new(), set.union)
        |> set.filter(fn(x) { !dict.has_key(new_distances, x) })
      distances_to_edge_loop(graph, new_distances, neighbours, distance + 1)
    }
  }
}
