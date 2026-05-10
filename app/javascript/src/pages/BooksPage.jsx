import { useEffect, useState } from "react"
import { fetchBooks } from "../services/api"

export default function BooksPage() {
  const [books, setBooks] = useState([])
  const [pagination, setPagination] = useState(null)
  const [page, setPage] = useState(1)
  const [isLoading, setIsLoading] = useState(true)
  const [error, setError] = useState(null)

  useEffect(() => {
    let isMounted = true

    setIsLoading(true)
    setError(null)

    fetchBooks(page)
      .then((data) => {
        if (!isMounted) return

        setBooks(data.books)
        setPagination(data.pagination)
      })
      .catch((requestError) => {
        if (!isMounted) return

        if (requestError.response?.status === 401) {
          setError("Please login to view the book collection.")
        } else {
          setError("Unable to load books. Please try again.")
        }
      })
      .finally(() => {
        if (isMounted) setIsLoading(false)
      })

    return () => {
      isMounted = false
    }
  }, [page])

  function goToPage(nextPage) {
    if (!nextPage || nextPage === page || isLoading) return

    setPage(nextPage)
  }

  const pageNumbers = pagination
    ? Array.from({ length: pagination.total_pages }, (_, index) => index + 1)
    : []

  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <main className="mx-auto max-w-5xl rounded-3xl bg-white p-6 shadow-xl sm:p-10">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.25em] text-blue-600">Collection</p>
            <h1 className="mt-2 text-3xl font-bold tracking-tight text-slate-950 sm:text-4xl">Books</h1>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-600">
              Browse the library catalog, 5 books per page.
            </p>
          </div>
          <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/">
            Back home
          </a>
        </div>

        <section className="mt-10">
          {isLoading ? (
            <div className="rounded-2xl border border-slate-200 bg-slate-50 p-6 text-sm font-medium text-slate-600">
              Loading books...
            </div>
          ) : error ? (
            <div className="rounded-2xl border border-amber-200 bg-amber-50 p-6 text-sm text-amber-800">
              <p className="font-semibold">{error}</p>
              <a className="mt-4 inline-block rounded-xl bg-amber-600 px-5 py-3 font-semibold text-white transition hover:bg-amber-700" href="/login">
                Login
              </a>
            </div>
          ) : books.length === 0 ? (
            <div className="rounded-2xl border border-slate-200 bg-slate-50 p-6 text-sm font-medium text-slate-600">
              No books are available yet.
            </div>
          ) : (
            <>
              <div className="mb-5 flex flex-col gap-2 text-sm text-slate-600 sm:flex-row sm:items-center sm:justify-between">
                <p>
                  Showing page <span className="font-semibold text-slate-900">{pagination.page}</span> of{" "}
                  <span className="font-semibold text-slate-900">{pagination.total_pages}</span>
                </p>
                <p>
                  {books.length} of {pagination.total_count} books
                </p>
              </div>

              <div className="grid gap-5 lg:grid-cols-2">
                {books.map((book) => (
                  <article className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:border-blue-200 hover:shadow-lg" key={book.id}>
                    <div className="grid gap-0 sm:grid-cols-[150px_1fr]">
                      <div className="bg-slate-900 p-4">
                        <div className="mx-auto aspect-[2/3] max-w-[150px] overflow-hidden rounded-xl bg-slate-800 shadow-lg ring-1 ring-white/10">
                          <img
                            alt={`${book.title} cover`}
                            className="h-full w-full object-cover"
                            height="240"
                            loading="lazy"
                            src={`https://loremflickr.com/320/240/library,book?lock=${book.id}`}
                            width="320"
                          />
                        </div>
                      </div>

                      <div className="flex flex-col justify-between p-5">
                        <div>
                          <div className="flex items-start justify-between gap-4">
                            <div>
                              <h2 className="text-xl font-bold leading-tight text-slate-950">{book.title}</h2>
                              <p className="mt-2 text-sm text-slate-600">by {book.author}</p>
                            </div>
                            <span className="shrink-0 rounded-full bg-blue-50 px-3 py-1 text-xs font-semibold text-blue-700">
                              {book.genre}
                            </span>
                          </div>
                        </div>

                        <dl className="mt-6 grid grid-cols-2 gap-3 text-sm">
                          <div className="rounded-xl bg-slate-50 p-3">
                            <dt className="text-slate-500">ISBN</dt>
                            <dd className="mt-1 break-words font-semibold text-slate-800">{book.isbn}</dd>
                          </div>
                          <div className="rounded-xl bg-slate-50 p-3">
                            <dt className="text-slate-500">Copies</dt>
                            <dd className="mt-1 font-semibold text-slate-800">{book.total_copies}</dd>
                          </div>
                        </dl>
                      </div>
                    </div>
                  </article>
                ))}
              </div>

              <nav className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between" aria-label="Books pagination">
                <button
                  className="rounded-xl border border-slate-300 px-5 py-3 font-semibold text-slate-800 transition hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-50"
                  disabled={!pagination.previous_page || isLoading}
                  onClick={() => goToPage(pagination.previous_page)}
                  type="button"
                >
                  Previous
                </button>

                <div className="flex flex-wrap justify-center gap-2">
                  {pageNumbers.map((pageNumber) => (
                    <button
                      className={
                        pageNumber === pagination.page
                          ? "rounded-xl bg-blue-600 px-4 py-2 font-semibold text-white"
                          : "rounded-xl border border-slate-300 px-4 py-2 font-semibold text-slate-700 transition hover:bg-slate-50"
                      }
                      disabled={pageNumber === pagination.page || isLoading}
                      key={pageNumber}
                      onClick={() => goToPage(pageNumber)}
                      type="button"
                    >
                      {pageNumber}
                    </button>
                  ))}
                </div>

                <button
                  className="rounded-xl border border-slate-300 px-5 py-3 font-semibold text-slate-800 transition hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-50"
                  disabled={!pagination.next_page || isLoading}
                  onClick={() => goToPage(pagination.next_page)}
                  type="button"
                >
                  Next
                </button>
              </nav>
            </>
          )}
        </section>
      </main>
    </div>
  )
}
