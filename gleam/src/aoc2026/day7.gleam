import aoc/input
import aoc/parse
import aoc/point.{type Point, Point}
import aoc/tools
import argv
import gleam/dict.{type Dict}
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
  solve_1(input.load(2026, 7))
}

fn part_2() -> String {
  solve_2(input.load(2026, 7))
}

pub fn solve_1(data: String) -> String {
  data
  |> parse_data
  |> get_location("SHOVEL")
  |> point.to_string
}

pub fn solve_2(data: String) -> String {
  let connected_to_x =
    data
    |> parse_data_2
    |> instructions_to_graph
    |> connected_nodes("X")
  let instructions =
    data
    |> parse.splitlines
    |> list.map(string_to_instruction)
    |> list.filter(fn(k) { set.contains(connected_to_x, k.0) })
  list.append(
    set.map(connected_to_x, variable_to_smtlib) |> set.to_list |> list.flatten,
    list.flat_map(instructions, instruction_to_smtlib),
  )
  |> string.join("\n")
  <> "\n(check-sat)\n(get-value (Xx))\n(get-value (Xy))"
}

pub type Instruction {
  Location(coordinates: Point)
  Between(a: String, b: String)
  From(vector: Point, from: String)
  Beyond(from: String, to: String)
}

pub fn parse_point(s: String) -> Point {
  case point.from_string(s) {
    Ok(p) -> p
    Error(_) -> panic as { s <> " could not be parsed as a point" }
  }
}

pub fn string_to_instruction(s: String) -> #(String, Instruction) {
  case s |> string.trim |> string.split(" ") {
    [x, "is", "at", p] -> #(x, Location(parse_point(p)))
    [x, "is", "between", a, "and", b] -> #(x, Between(a, b))
    [x, "is", v, "from", y] -> #(
      x,
      From(v |> string.replace("+", "") |> parse_point, y),
    )
    _ -> panic as { s <> " could not be parsed" }
  }
}

pub fn parse_data(data: String) -> Dict(String, Instruction) {
  // It turns out this is incomplete, some names are defined more than once
  data
  |> parse.splitlines
  |> list.map(string_to_instruction)
  |> dict.from_list
}

pub fn get_location(
  instructions: Dict(String, Instruction),
  name: String,
) -> Point {
  case dict.get(instructions, name) {
    Ok(Location(p)) -> p
    Ok(Between(a, b)) -> {
      let pa = get_location(instructions, a)
      let pb = get_location(instructions, b)
      Point(pa.x + { pb.x - pa.x } / 2, pa.y + { pb.y - pa.y } / 2)
    }
    Ok(From(vector, from)) ->
      point.add(vector, get_location(instructions, from))
    Ok(Beyond(_, _)) -> panic as "Using Beyond is incompatible with this method"
    Error(_) -> panic as { name <> " not in instructions" }
  }
}

pub fn string_to_instructions(s: String) -> List(#(String, Instruction)) {
  case s |> string.trim |> string.split(" ") {
    [x, "is", "at", p] -> [#(x, Location(parse_point(p)))]
    [x, "is", "between", a, "and", b] -> [
      #(x, Between(a, b)),
      #(a, Beyond(b, x)),
      #(b, Beyond(a, x)),
    ]
    [x, "is", v, "from", y] -> {
      let d = v |> string.replace("+", "") |> parse_point
      [#(x, From(d, y)), #(y, From(point.negate(d), x))]
    }
    _ -> panic as { s <> " could not be parsed" }
  }
}

pub fn parse_data_2(data: String) -> Dict(String, List(Instruction)) {
  data
  |> parse.splitlines
  |> list.flat_map(string_to_instructions)
  |> list.fold(dict.new(), fn(acc, instruction_pair) {
    let #(x, instruction) = instruction_pair
    dict.insert(
      acc,
      x,
      set.insert(tools.get_default(acc, x, set.new()), instruction),
    )
  })
  |> dict.map_values(fn(_, v) { set.to_list(v) })
}

pub fn get_location_2(
  instructions: Dict(String, List(Instruction)),
  name: String,
) -> String {
  let resolved = resolve(dict.new(), instructions)
  case dict.get(resolved, name) {
    Ok(p) -> point.to_string(p)
    Error(_) -> "Not found"
  }
}

pub fn resolve(
  resolved: Dict(String, Point),
  unresolved: Dict(String, List(Instruction)),
) -> Dict(String, Point) {
  let #(new_resolved, new_unresolved) =
    resolve_pass(resolved, unresolved, dict.to_list(unresolved))
  case dict.size(unresolved) == dict.size(new_unresolved) {
    True -> {
      echo new_unresolved
      new_resolved
    }
    False -> resolve(new_resolved, new_unresolved)
  }
}

pub fn resolve_pass(
  resolved: Dict(String, Point),
  unresolved: Dict(String, List(Instruction)),
  to_check: List(#(String, List(Instruction))),
) -> #(Dict(String, Point), Dict(String, List(Instruction))) {
  case to_check {
    [] -> #(resolved, unresolved)
    [#(name, instructions), ..tail] ->
      case try_resolves(instructions, resolved) {
        Ok(p) ->
          resolve_pass(
            dict.insert(resolved, name, p),
            dict.delete(unresolved, name),
            tail,
          )
        Error(_) -> resolve_pass(resolved, unresolved, tail)
      }
  }
}

pub fn try_resolves(
  instructions: List(Instruction),
  resolved: Dict(String, Point),
) -> Result(Point, Nil) {
  case instructions {
    [head, ..tail] ->
      case try_resolve(head, resolved) {
        Ok(p) -> Ok(p)
        Error(_) -> try_resolves(tail, resolved)
      }
    [] -> Error(Nil)
  }
}

pub fn try_resolve(
  instruction: Instruction,
  resolved: Dict(String, Point),
) -> Result(Point, Nil) {
  case instruction {
    Location(p) -> Ok(p)
    Between(a, b) ->
      case dict.get(resolved, a), dict.get(resolved, b) {
        Ok(pa), Ok(pb) ->
          Ok(Point(pa.x + { pb.x - pa.x } / 2, pa.y + { pb.y - pa.y } / 2))
        _, _ -> Error(Nil)
      }
    From(d, x) ->
      case dict.get(resolved, x) {
        Ok(px) -> Ok(point.add(px, d))
        _ -> Error(Nil)
      }
    Beyond(a, b) ->
      case dict.get(resolved, a), dict.get(resolved, b) {
        Ok(pa), Ok(pb) ->
          Ok(point.add(pa, point.multiply(point.subtract(pb, pa), 2)))
        _, _ -> Error(Nil)
      }
  }
}

pub fn add_edge(graph: Dict(a, Set(a)), from: a, to: a) -> Dict(a, Set(a)) {
  dict.insert(
    graph,
    from,
    set.insert(tools.get_default(graph, from, set.new()), to),
  )
}

pub fn add_bidirectional_edge(
  graph: Dict(a, Set(a)),
  node_1: a,
  node_2: a,
) -> Dict(a, Set(a)) {
  graph |> add_edge(node_1, node_2) |> add_edge(node_2, node_1)
}

pub fn instructions_to_graph(
  instructions: Dict(String, List(Instruction)),
) -> Dict(String, Set(String)) {
  dict.fold(instructions, dict.new(), fn(graph, name, inner_instructions) {
    list.fold(inner_instructions, graph, fn(g, instruction) {
      case instruction {
        Location(_) -> g
        Between(a, b) -> {
          g
          |> add_bidirectional_edge(name, a)
          |> add_bidirectional_edge(name, b)
        }
        From(_, a) -> {
          g |> add_bidirectional_edge(name, a)
        }
        Beyond(a, b) -> {
          g
          |> add_bidirectional_edge(name, a)
          |> add_bidirectional_edge(name, b)
        }
      }
    })
  })
}

pub fn connected_nodes(graph: Dict(a, Set(a)), from: a) -> Set(a) {
  connected_nodes_loop(graph, set.from_list([from]), [from])
}

pub fn connected_nodes_loop(
  graph: Dict(a, Set(a)),
  seen: Set(a),
  queue: List(a),
) -> Set(a) {
  case queue {
    [] -> seen
    [head, ..tail] -> {
      let neighbours = tools.get_default(graph, head, set.new())
      connected_nodes_loop(
        graph,
        set.union(seen, neighbours),
        neighbours
          |> set.difference(seen)
          |> set.fold(tail, list.prepend),
      )
    }
  }
}

pub fn variable_to_smtlib(name: String) -> List(String) {
  [
    "(declare-const " <> name <> "x Real)",
    "(declare-const " <> name <> "y Real)",
  ]
}

pub fn number_to_smtlib(x: Int) -> String {
  case x < 0 {
    True -> "(- " <> int.to_string(-x) <> ")"
    False -> int.to_string(x)
  }
}

pub fn instruction_to_smtlib(
  instruction_pair: #(String, Instruction),
) -> List(String) {
  // I miss f-strings
  let #(name, instruction) = instruction_pair
  case instruction {
    Location(Point(x, y)) -> [
      "(assert (= " <> name <> "x " <> number_to_smtlib(x) <> "))",
      "(assert (= " <> name <> "y " <> number_to_smtlib(y) <> "))",
    ]
    Between(a, b) -> [
      "(assert (= (* 2 (- "
        <> name
        <> "x "
        <> a
        <> "x)) (- "
        <> b
        <> "x "
        <> a
        <> "x)))",
      "(assert (= (* 2 (- "
        <> name
        <> "y "
        <> a
        <> "y)) (- "
        <> b
        <> "y "
        <> a
        <> "y)))",
    ]
    From(Point(dx, dy), a) -> [
      "(assert (= (+ "
        <> a
        <> "x "
        <> number_to_smtlib(dx)
        <> ") "
        <> name
        <> "x))",
      "(assert (= (+ "
        <> a
        <> "y "
        <> number_to_smtlib(dy)
        <> ") "
        <> name
        <> "y))",
    ]
    Beyond(_, _) -> []
  }
}
