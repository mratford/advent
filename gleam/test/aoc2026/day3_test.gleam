import aoc2026/day3
import gleam/list

const test_data_1 = "#...#
.....
.....
.....
#...#"

const test_data_2 = ".#..#
.....
.....
.#..#
.....
"

const test_data_3 = ".....
.....
.##..
.##..
.....
"

const test_data_4 = "#.###
.##.#
##.##
.#.#.
.##.#
"

pub fn part_1_test() {
  assert list.map(
      [test_data_1, test_data_2, test_data_3, test_data_4],
      day3.solve_1,
    )
    == list.repeat("1", 4)
}

pub fn part_2_test() {
  True
}
