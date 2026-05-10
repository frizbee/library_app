books = [
  { title: "The Silent Archive", author: "Miriam Hale", genre: "Literary Fiction", isbn: "9780143127741", total_copies: 6 },
  { title: "Margins of Memory", author: "Elena Brooks", genre: "Historical Fiction", isbn: "9780062315007", total_copies: 4 },
  { title: "Catalog of Stars", author: "Julian Marsh", genre: "Science Fiction", isbn: "9780345539847", total_copies: 5 },
  { title: "The Last Typesetter", author: "Nora Finch", genre: "Mystery", isbn: "9780316556347", total_copies: 3 },
  { title: "Paper Lantern Road", author: "Aisha Monroe", genre: "Contemporary Fiction", isbn: "9780525559474", total_copies: 7 },
  { title: "The Indexer's Daughter", author: "Clara Bennett", genre: "Family Saga", isbn: "9780593318171", total_copies: 4 },
  { title: "Borrowed Kingdoms", author: "Theo Carver", genre: "Fantasy", isbn: "9781250313195", total_copies: 8 },
  { title: "Footnotes at Midnight", author: "Samuel Ortiz", genre: "Thriller", isbn: "9781984822178", total_copies: 5 },
  { title: "The Bookbinder's Map", author: "Iris Calloway", genre: "Adventure", isbn: "9780063021426", total_copies: 6 },
  { title: "Ink and Ash", author: "Mae Whitaker", genre: "Historical Mystery", isbn: "9780451492052", total_copies: 4 },
  { title: "Stacks of Winter", author: "Graham Ellis", genre: "Literary Mystery", isbn: "9780735224292", total_copies: 3 },
  { title: "A Reader's Compass", author: "Leah Sterling", genre: "Memoir", isbn: "9780399590504", total_copies: 5 },
  { title: "The Quiet Folio", author: "Henry Vale", genre: "Literary Fiction", isbn: "9780812993547", total_copies: 6 },
  { title: "Chapter House", author: "Amelia Rowe", genre: "Romance", isbn: "9780593438534", total_copies: 7 },
  { title: "The Librarian of Glass", author: "Victor Lang", genre: "Fantasy", isbn: "9780316407045", total_copies: 5 },
  { title: "First Edition Lies", author: "Daphne Cole", genre: "Crime", isbn: "9780062963673", total_copies: 4 },
  { title: "The Reading Room", author: "Eleanor Price", genre: "Drama", isbn: "9780525657743", total_copies: 6 },
  { title: "Codex River", author: "Malcolm Reed", genre: "Adventure Fiction", isbn: "9780307593313", total_copies: 5 },
  { title: "The Publisher's Secret", author: "Rachel Stone", genre: "Suspense", isbn: "9781982158934", total_copies: 4 },
  { title: "Where Stories Sleep", author: "Naomi Hart", genre: "Young Adult", isbn: "9780062498533", total_copies: 8 }
]

books.each do |attributes|
  Book.find_or_initialize_by(isbn: attributes[:isbn]).tap do |book|
    book.assign_attributes(attributes)
    book.save!
  end
end
