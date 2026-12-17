import gleam/list
import gleam/set.{type Set}

pub opaque type Uque(a) {
  Uque(list: List(a), set: Set(a))
}

pub fn new() -> Uque(a) {
  Uque([], set.new())
}

pub fn push(queue: Uque(a), to_add: a) -> Uque(a) {
  case set.contains(queue.set, to_add) {
    True -> queue
    False ->
      Uque(list.prepend(queue.list, to_add), set.insert(queue.set, to_add))
  }
}

pub fn pop(queue: Uque(a)) -> Result(#(a, Uque(a)), Nil) {
  case queue.list {
    [x, ..xs] -> Ok(#(x, Uque(xs, set.delete(queue.set, x))))
    [] -> Error(Nil)
  }
}

pub fn contains(queue: Uque(a), x: a) -> Bool {
  set.contains(queue.set, x)
}

pub fn is_empty(queue: Uque(a)) -> Bool {
  set.is_empty(queue.set)
}

pub fn size(queue: Uque(a)) -> Int {
  set.size(queue.set)
}
