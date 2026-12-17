import aoc2026/day9

const test_data_1 = "F-7
|#|
L-J"

const test_data_2 = "..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
.........."

pub fn part_1_test() {
  assert day9.solve_1(test_data_1) == "50104"
  assert day9.solve_1(test_data_2) == "1853455"
}

pub fn part_2_test() {
  True
}
