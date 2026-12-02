import aoc2026/day2

pub fn part_1_test() {
  assert day2.solve_1("obbvb") == "16"
  assert day2.solve_1("roygbv") == "11"
  assert day2.solve_1("vbgyor") == "30"
  assert day2.solve_1("vvvvvv") == "35"
}

pub fn colour_distance_test() {
  assert day2.colour_distance("r", "o") == 1
  assert day2.colour_distance("o", "b") == 3
  assert day2.colour_distance("b", "b") == 6
  assert day2.colour_distance("v", "b") == 5
}

pub fn part_2_test() {
  assert day2.solve_2("rybryb") == "32"
  assert day2.solve_2("vrvbvg") == "33"
  assert day2.solve_2("groovyyoyo") == "55"
  assert day2.solve_2("roygbvroygbvroygbv") == "103"
}
