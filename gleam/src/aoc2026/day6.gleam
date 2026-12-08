import aoc/input
import aoc/parse
import aoc/point.{type Point}
import aoc/tools
import argv
import gleam/deque.{type Deque}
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

pub fn solve_2(data: String) -> String {
  // Find the Manhattan distances from the target node to the reference points,
  // find all the possible coordinates that distance from each reference, then
  // hopefully there'll be one coordinate common to each set.
  // Update; there isn't, there are 18 possibles and I'm ashamed to say I typed
  // them into the answer box one by one.
  let graph = parse_data(data)
  let distances =
    list.fold([1, 2, 3], dict.new(), fn(acc, x) {
      dict.insert(acc, x, distance(graph, x, 2026))
    })
  let coordinates =
    dict.from_list([
      #(1, point.new(47, 30)),
      #(2, point.new(29, 59)),
      #(3, point.new(56, 35)),
    ])
  let _ =
    dict.map_values(distances, fn(n, d) {
      coordinates_from(tools.get_default(coordinates, n, point.new(-1, -1)), d)
    })
    |> echo
    |> dict.values
    |> list.reduce(set.intersection)
    |> echo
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

pub fn distance(graph: Graph, node_a: Int, node_b: Int) -> Int {
  distance_loop(
    graph,
    node_b,
    deque.from_list([#(node_a, 0)]),
    set.from_list([1]),
  )
}

pub fn distance_loop(
  graph: Graph,
  destination: Int,
  queue: Deque(#(Int, Int)),
  seen: Set(Int),
) -> Int {
  case deque.pop_front(queue) {
    Ok(#(#(node, distance), _)) if node == destination -> distance
    Ok(#(#(node, distance), new_queue)) -> {
      let neighbours = tools.get_default(graph, node, set.new())
      distance_loop(
        graph,
        destination,
        set.fold(neighbours, new_queue, fn(q, n) {
          case set.contains(seen, n) {
            True -> q
            False -> deque.push_back(q, #(n, distance + 1))
          }
        }),
        set.union(seen, neighbours),
      )
    }
    Error(_) -> panic as "Ran out of nodes to search"
  }
}

pub fn int_to_points(x: Int) -> Set(Point) {
  int.range(0, x, set.new(), fn(acc, i) { set.insert(acc, point.new(i, x - i)) })
}

pub fn coordinates_from(p: Point, distance: Int) -> Set(Point) {
  set.fold(int_to_points(distance), set.new(), fn(acc, d) {
    acc
    |> set.insert(point.add(p, d))
    |> set.insert(point.add(p, point.new(d.x, -d.y)))
    |> set.insert(point.add(p, point.new(-d.x, d.y)))
    |> set.insert(point.add(p, point.new(-d.x, -d.y)))
  })
}
