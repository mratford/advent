import aoc/input
import aoc/parse
import argv
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub fn main() -> Nil {
  case argv.load().arguments {
    ["1"] -> io.println(part_1())
    ["2"] -> io.println(part_2())
    _ -> io.println("usage: ./program <1 or 2>")
  }
}

fn part_1() -> String {
  solve_1(input.load(2015, 7))
}

fn part_2() -> String {
  solve_2(input.load(2015, 7))
}

pub fn solve_1(input: String) -> String {
  let circuit = string_to_circuit(input)
  signal_at("a", circuit)
  |> int.to_string
}

pub fn solve_2(input: String) -> String {
  let circuit = string_to_circuit(input)
  let old_answer = signal_at("a", circuit)
  signal_at("a", dict.insert(circuit, "b", CircuitWire(Signal(old_answer))))
  |> int.to_string
}

pub type Wire {
  WireID(id: String)
  Signal(signal: Int)
}

pub type Component {
  CircuitWire(wire: Wire)
  And(wire_1: Wire, wire_2: Wire)
  Or(wire_1: Wire, wire_2: Wire)
  Not(component: Wire)
  LShift(component: Wire, shift: Int)
  RShift(component: Wire, shift: Int)
}

pub fn signal_at(id: String, circuit: Dict(String, Component)) -> Int {
  let #(result, _) = signal_at_memo(WireID(id), circuit, dict.new())
  result
}

pub fn signal_at_memo(
  wire: Wire,
  circuit: Dict(String, Component),
  cache: Dict(Wire, Int),
) -> #(Int, Dict(Wire, Int)) {
  case dict.get(cache, wire) {
    Ok(signal) -> #(signal, cache)
    Error(_) -> {
      case wire {
        Signal(signal) -> #(signal, dict.insert(cache, wire, signal))
        WireID(id) ->
          case dict.get(circuit, id) {
            Ok(component) ->
              case component {
                CircuitWire(Signal(signal)) -> #(
                  signal,
                  dict.insert(cache, wire, signal),
                )
                CircuitWire(wire_id) -> {
                  let #(result, cache) = signal_at_memo(wire_id, circuit, cache)
                  #(result, dict.insert(cache, wire, result))
                }
                And(x, y) -> {
                  let #(signal_x, cache) = signal_at_memo(x, circuit, cache)
                  let #(signal_y, cache) = signal_at_memo(y, circuit, cache)
                  let result =
                    int.bitwise_and(signal_x, signal_y) |> sixteen_bits
                  #(result, dict.insert(cache, wire, result))
                }
                Or(x, y) -> {
                  let #(signal_x, cache) = signal_at_memo(x, circuit, cache)
                  let #(signal_y, cache) = signal_at_memo(y, circuit, cache)
                  let result =
                    int.bitwise_or(signal_x, signal_y) |> sixteen_bits
                  #(result, dict.insert(cache, wire, result))
                }
                Not(x) -> {
                  let #(signal_x, cache) = signal_at_memo(x, circuit, cache)
                  let result = int.bitwise_not(signal_x) |> sixteen_bits
                  #(result, dict.insert(cache, wire, result))
                }
                LShift(x, s) -> {
                  let #(signal_x, cache) = signal_at_memo(x, circuit, cache)
                  let result =
                    int.bitwise_shift_left(signal_x, s) |> sixteen_bits
                  #(result, dict.insert(cache, wire, result))
                }
                RShift(x, s) -> {
                  let #(signal_x, cache) = signal_at_memo(x, circuit, cache)
                  let result =
                    int.bitwise_shift_right(signal_x, s) |> sixteen_bits
                  #(result, dict.insert(cache, wire, result))
                }
              }
            Error(_) -> panic as { id <> " not in circuit" }
          }
      }
    }
  }
}

pub fn string_to_component(s: String) -> Component {
  case string.split(s, " ") {
    [wire] -> CircuitWire(string_to_wire(wire))
    [x, "AND", y] -> And(string_to_wire(x), string_to_wire(y))
    [x, "OR", y] -> Or(string_to_wire(x), string_to_wire(y))
    ["NOT", x] -> Not(string_to_wire(x))
    [x, "LSHIFT", s] -> LShift(string_to_wire(x), string_to_shift(s))
    [x, "RSHIFT", s] -> RShift(string_to_wire(x), string_to_shift(s))
    _ -> panic as { s <> " can not be parsed as a component" }
  }
}

pub fn sixteen_bits(x: Int) -> Int {
  int.bitwise_and(x, 65_535)
}

pub fn string_to_shift(s: String) -> Int {
  case int.parse(s) {
    Ok(shift) -> shift
    Error(_) -> panic as { s <> " can not be parsed as a shift" }
  }
}

pub fn string_to_wire(s: String) -> Wire {
  case int.parse(s) {
    Ok(x) -> Signal(x |> sixteen_bits)
    Error(_) -> WireID(s)
  }
}

pub fn add_to_circuit(
  circuit: Dict(String, Component),
  s: String,
) -> Dict(String, Component) {
  case string.split(s, " -> ") {
    [component, id] -> dict.insert(circuit, id, string_to_component(component))
    _ -> panic as { s <> " could not be parsed as an instruction" }
  }
}

pub fn string_to_circuit(s: String) -> Dict(String, Component) {
  s
  |> parse.splitlines()
  |> list.fold(dict.new(), add_to_circuit)
}
