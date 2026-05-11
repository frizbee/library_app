import { useEffect, useState } from "react"
import BookCard from "../components/BookCard"
import BookSearchForm from "../components/BookSearchForm"
import { borrowBook, currentSession, deleteBook, fetchBooks } from "../services/api"

function pageFromUrl() {
  const pageParam = new URLSearchParams(window.location.search).get("page")
  const parsedPage = Number.parseInt(pageParam, 10)

  return Number.isInteger(parsedPage) && parsedPage > 0 ? parsedPage : 1
}

function queryFromUrl() {
  return new URLSearchParams(window.location.search).get("q") || ""
}

function updateBooksUrl({ page, q }) {
  const url = new URL(window.location.href)

  if (q.trim()) {
    url.searchParams.set("q", q.trim())
  } else {
    url.searchParams.delete("q")
  }

  if (page > 1) {
    url.searchParams.set("page", page)
  } else {
    url.searchParams.delete("page")
  }

  window.history.pushState({ page, q }, "", url)
}

export default function BooksPage() {
  const [books, setBooks] = useState([])
  const [pagination, setPagination] = useState(null)
  const [page, setPage] = useState(pageFromUrl)
  const [query, setQuery] = useState(queryFromUrl)
  const [user, setUser] = useState(null)
  const [isLoading, setIsLoading] = useState(true)
  const [borrowingBookId, setBorrowingBookId] = useState(null)
  const [isDeleting, setIsDeleting] = useState(false)
  const [error, setError] = useState(null)
  const [notice, setNotice] = useState(null)

  useEffect(() => {
    function handlePopState() {
      setPage(pageFromUrl())
      setQuery(queryFromUrl())
    }

    window.addEventListener("popstate", handlePopState)

    return () => {
      window.removeEventListener("popstate", handlePopState)
    }
  }, [])

  useEffect(() => {
    let isMounted = true

    currentSession()
      .then((data) => {
        if (isMounted) setUser(data.user)
      })
      .catch(() => {
        if (isMounted) setUser(null)
      })

    return () => {
      isMounted = false
    }
  }, [])

  useEffect(() => {
    let isMounted = true

    setIsLoading(true)
    setError(null)

    fetchBooks({ page, q: query })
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
  }, [page, query])

  function goToPage(nextPage) {
    if (!nextPage || nextPage === page || isLoading) return

    updateBooksUrl({ page: nextPage, q: query })
    setPage(nextPage)
  }

  function handleSearch(nextQuery) {
    const normalizedQuery = nextQuery.trim()

    setNotice(null)
    updateBooksUrl({ page: 1, q: normalizedQuery })
    setQuery(normalizedQuery)
    setPage(1)
  }

  async function handleDeleteBook(book) {
    const confirmed = window.confirm(`Delete "${book.title}"? This action cannot be undone.`)
    if (!confirmed) return

    setIsDeleting(true)
    setError(null)
    setNotice(null)

    try {
      await deleteBook(book.id)
      const data = await fetchBooks({ page, q: query })

      if (data.books.length === 0 && page > 1) {
        const previousPage = page - 1

        updateBooksUrl({ page: previousPage, q: query })
        setPage(previousPage)
      } else {
        setBooks(data.books)
        setPagination(data.pagination)
      }

      setNotice(`"${book.title}" was deleted.`)
    } catch (requestError) {
      if (requestError.response?.status === 403) {
        setError("Only librarian users can delete books.")
      } else {
        setError("Unable to delete book. Please try again.")
      }
    } finally {
      setIsDeleting(false)
    }
  }

  async function handleBorrowBook(book) {
    setBorrowingBookId(book.id)
    setError(null)
    setNotice(null)

    try {
      await borrowBook(book.id)
      const data = await fetchBooks({ page, q: query })

      setBooks(data.books)
      setPagination(data.pagination)
      setNotice(`"${book.title}" was borrowed.`)
    } catch (requestError) {
      if (requestError.response?.status === 409) {
        setError(requestError.data?.errors?.join(", ") || "This book cannot be borrowed right now.")
      } else if (requestError.response?.status === 403) {
        setError("Only member users can borrow books.")
      } else {
        setError("Unable to borrow book. Please try again.")
      }
    } finally {
      setBorrowingBookId(null)
    }
  }

  const pageNumbers = pagination
    ? Array.from({ length: pagination.total_pages }, (_, index) => index + 1)
    : []
  const canManageBooks = user?.role === "librarian"
  const canBorrowBooks = user?.role === "member"

  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <main className="mx-auto max-w-5xl rounded-3xl bg-white p-6 shadow-xl sm:p-10">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.25em] text-blue-600">Collection</p>
            <h1 className="mt-2 text-3xl font-bold tracking-tight text-slate-950 sm:text-4xl">Book Mangement</h1>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-600">
              Browse the library catalog, {pagination && <> {pagination.per_page}</>} books per page.
            </p>
          </div>
          <div className="flex flex-col gap-3 sm:flex-row">
            {canManageBooks ? (
              <a className="rounded-xl bg-blue-600 px-5 py-3 text-center font-semibold text-white transition hover:bg-blue-700" href="/books/new">
                Add book
              </a>
            ) : null}
            <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/">
              Back home
            </a>
          </div>
        </div>

        <BookSearchForm isLoading={isLoading} onSubmit={handleSearch} query={query} />

        <section className="mt-10">
          {notice ? (
            <div className="mb-5 rounded-2xl border border-green-200 bg-green-50 p-4 text-sm font-medium text-green-700">
              {notice}
            </div>
          ) : null}

          {error && books.length > 0 ? (
            <div className="mb-5 rounded-2xl border border-amber-200 bg-amber-50 p-4 text-sm font-medium text-amber-800">
              {error}
            </div>
          ) : null}

          {isLoading ? (
            <div className="rounded-2xl border border-slate-200 bg-slate-50 p-6 text-sm font-medium text-slate-600">
              Loading books...
            </div>
          ) : error && books.length === 0 ? (
            <div className="rounded-2xl border border-amber-200 bg-amber-50 p-6 text-sm text-amber-800">
              <p className="font-semibold">{error}</p>
              {error === "Please login to view the book collection." ? (
                <a className="mt-4 inline-block rounded-xl bg-amber-600 px-5 py-3 font-semibold text-white transition hover:bg-amber-700" href="/login">
                  Login
                </a>
              ) : null}
            </div>
          ) : books.length === 0 ? (
            <div className="rounded-2xl border border-slate-200 bg-slate-50 p-6 text-sm font-medium text-slate-600">
              {query ? "No books match your search." : "No books are available yet."}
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
                  <BookCard
                    book={book}
                    canBorrow={canBorrowBooks}
                    canManage={canManageBooks && !isDeleting}
                    isBorrowing={borrowingBookId === book.id}
                    key={book.id}
                    onBorrow={handleBorrowBook}
                    onDelete={handleDeleteBook}
                  />
                ))}
              </div>

              <nav className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between" aria-label="Books pagination">
                <button
                  className="cursor-pointer rounded-xl border border-slate-300 px-5 py-3 font-semibold text-slate-800 transition hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-50"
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
                          ? "cursor-pointer rounded-xl bg-blue-600 px-4 py-2 font-semibold text-white disabled:cursor-not-allowed"
                          : "cursor-pointer rounded-xl border border-slate-300 px-4 py-2 font-semibold text-slate-700 transition hover:bg-slate-50 disabled:cursor-not-allowed"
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
                  className="cursor-pointer rounded-xl border border-slate-300 px-5 py-3 font-semibold text-slate-800 transition hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-50"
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
