import aoc2015/day7

pub fn test_data() {
  "123 -> x
456 -> y
x AND y -> d
x OR y -> e
x LSHIFT 2 -> f
y RSHIFT 2 -> g
NOT x -> h
NOT y -> i"
}

// d: 72
// e: 507
// f: 492
// g: 114
// h: 65412
// i: 65079
// x: 123
// y: 456
pub fn part_1_test() {
  let circuit = day7.string_to_circuit(test_data())
  assert day7.signal_at("d", circuit) == 72
  assert day7.signal_at("e", circuit) == 507
  assert day7.signal_at("f", circuit) == 492
  assert day7.signal_at("g", circuit) == 114
  assert day7.signal_at("h", circuit) == 65_412
  assert day7.signal_at("i", circuit) == 65_079
  assert day7.signal_at("x", circuit) == 123
}

pub fn part_2_test() {
  True
}
