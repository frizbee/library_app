import { useEffect, useState } from "react"
import NotificationToast from "../components/NotificationToast"
import { borrowBook, currentSession, deleteBook, fetchBook } from "../services/api"

export default function BookDetailsPage({ params }) {
  const [book, setBook] = useState(null)
  const [user, setUser] = useState(null)
  const [isLoading, setIsLoading] = useState(true)
  const [isBorrowing, setIsBorrowing] = useState(false)
  const [isDeleting, setIsDeleting] = useState(false)
  const [error, setError] = useState(null)
  const [notice, setNotice] = useState(null)

  useEffect(() => {
    let isMounted = true

    Promise.all([currentSession(), fetchBook(params.id)])
      .then(([sessionData, bookData]) => {
        if (!isMounted) return

        setUser(sessionData.user)
        setBook(bookData)
      })
      .catch((requestError) => {
        if (!isMounted) return

        if (requestError.response?.status === 401) {
          setError("Please login to view book details.")
        } else if (requestError.response?.status === 404) {
          setError("Book not found.")
        } else {
          setError("Unable to load book details. Please try again.")
        }
      })
      .finally(() => {
        if (isMounted) setIsLoading(false)
      })

    return () => {
      isMounted = false
    }
  }, [params.id])

  async function handleBorrowBook() {
    setIsBorrowing(true)
    setError(null)
    setNotice(null)

    try {
      await borrowBook(book.id)
      const updatedBook = await fetchBook(book.id)

      setBook(updatedBook)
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
      setIsBorrowing(false)
    }
  }

  async function handleDeleteBook() {
    const confirmed = window.confirm(`Delete "${book.title}"? This action cannot be undone.`)
    if (!confirmed) return

    setIsDeleting(true)
    setError(null)
    setNotice(null)

    try {
      await deleteBook(book.id)
      window.location.href = "/books"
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

  const availableCopies = book?.available_copies ?? book?.total_copies ?? 0
  const canBorrow = user?.role === "member"
  const canManage = user?.role === "librarian"

  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <NotificationToast message={error} onClose={() => setError(null)} />
      <NotificationToast message={notice} onClose={() => setNotice(null)} type="success" />

      <main className="mx-auto max-w-5xl overflow-hidden rounded-3xl bg-white shadow-xl">
        {isLoading ? (
          <div className="p-6 text-sm font-medium text-slate-600 sm:p-10">Loading book details...</div>
        ) : error && !book ? (
          <div className="p-6 sm:p-10">
            <div className="rounded-2xl border border-amber-200 bg-amber-50 p-6 text-sm text-amber-800">
              <p className="font-semibold">{error}</p>
              {error.includes("login") ? (
                <a className="mt-4 inline-block rounded-xl bg-amber-600 px-5 py-3 font-semibold text-white transition hover:bg-amber-700" href="/login">
                  Login
                </a>
              ) : null}
            </div>
          </div>
        ) : (
          <div className="grid lg:grid-cols-[320px_1fr]">
            <aside className="bg-slate-950 p-6 sm:p-10">
              <div className="mx-auto aspect-[2/3] max-w-[260px] overflow-hidden rounded-2xl bg-slate-900 shadow-2xl ring-1 ring-white/10">
                <img
                  alt={`${book.title} cover`}
                  className="h-full w-full object-cover"
                  src={`https://picsum.photos/520/780?random=${book.id ?? 1}`}
                />
              </div>
            </aside>

            <section className="p-6 sm:p-10">
              <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
                <div>
                  <p className="text-sm font-semibold uppercase tracking-[0.25em] text-blue-600">Book details</p>
                  <h1 className="mt-3 text-3xl font-bold tracking-tight text-slate-950 sm:text-5xl">{book.title}</h1>
                  <p className="mt-3 text-lg text-slate-600">by {book.author}</p>
                </div>
                <span className="w-fit rounded-full bg-blue-50 px-4 py-2 text-sm font-semibold text-blue-700">{book.genre}</span>
              </div>

              <dl className="mt-8 grid gap-4 text-sm sm:grid-cols-3">
                <div className="rounded-2xl bg-slate-50 p-4">
                  <dt className="text-slate-500">ISBN</dt>
                  <dd className="mt-2 break-words font-semibold text-slate-900">{book.isbn}</dd>
                </div>
                <div className="rounded-2xl bg-slate-50 p-4">
                  <dt className="text-slate-500">Total copies</dt>
                  <dd className="mt-2 font-semibold text-slate-900">{book.total_copies}</dd>
                </div>
                <div className="rounded-2xl bg-slate-50 p-4">
                  <dt className="text-slate-500">Available copies</dt>
                  <dd className="mt-2 font-semibold text-slate-900">{availableCopies}</dd>
                </div>
              </dl>

              <div className="mt-8 flex flex-col gap-3 sm:flex-row">
                {canBorrow ? (
                  <button
                    className="cursor-pointer rounded-xl bg-blue-600 px-5 py-3 font-semibold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:bg-slate-300"
                    disabled={isBorrowing || availableCopies <= 0}
                    onClick={handleBorrowBook}
                    type="button"
                  >
                    {availableCopies <= 0 ? "Unavailable" : isBorrowing ? "Borrowing..." : "Borrow book"}
                  </button>
                ) : null}
                {canManage ? (
                  <>
                    <a className="rounded-xl bg-blue-600 px-5 py-3 text-center font-semibold text-white transition hover:bg-blue-700" href={`/books/${book.id}/edit`}>
                      Edit book
                    </a>
                    <button
                      className="cursor-pointer rounded-xl border border-red-200 px-5 py-3 font-semibold text-red-700 transition hover:bg-red-50 disabled:cursor-not-allowed disabled:opacity-60"
                      disabled={isDeleting}
                      onClick={handleDeleteBook}
                      type="button"
                    >
                      {isDeleting ? "Deleting..." : "Delete book"}
                    </button>
                  </>
                ) : null}
                <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/books">
                  Back to books
                </a>
                {user ? (
                  <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/dashboard">
                    Dashboard
                  </a>
                ) : null}
              </div>
            </section>
          </div>
        )}
      </main>
    </div>
  )
}
