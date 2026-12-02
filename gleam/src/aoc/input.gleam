import gleam/int
import gleam/string
import simplifile

pub fn load(year: Int, day: Int) -> String {
  case
    simplifile.read(
      "data/aoc"
      <> int.to_string(year)
      <> "/day"
      <> int.to_string(day)
      <> "/input",
    )
  {
    Ok(data) -> string.trim(data)
    Error(e) -> panic as { "Error: " <> simplifile.describe_error(e) }
  }
}
