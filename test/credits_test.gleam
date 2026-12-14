import gleam/list
import simplifile
import skogen/credits

pub fn every_credit_names_a_source_photo_test() {
  let assert Ok(names) = simplifile.read_directory("source-photos")
  assert credits.all != []
  list.each(credits.all, fn(credit) {
    assert list.contains(names, credit.photo <> ".png")
  })
}
