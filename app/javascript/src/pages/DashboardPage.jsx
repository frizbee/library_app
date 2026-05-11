import { useEffect, useState } from "react"
import NotificationToast from "../components/NotificationToast"
import { fetchDashboard, returnBook } from "../services/api"

function formatDate(value) {
  if (!value) return "Not set"

  return new Intl.DateTimeFormat("en", {
    day: "numeric",
    month: "short",
    year: "numeric",
  }).format(new Date(value))
}

function StatCard({ label, value, tone = "blue" }) {
  const toneClasses = {
    blue: "bg-blue-50 text-blue-700 ring-blue-100",
    amber: "bg-amber-50 text-amber-700 ring-amber-100",
    emerald: "bg-emerald-50 text-emerald-700 ring-emerald-100",
  }

  return (
    <article className={`rounded-3xl p-6 ring-1 ${toneClasses[tone]}`}>
      <p className="text-sm font-semibold uppercase tracking-[0.18em] opacity-80">{label}</p>
      <p className="mt-4 text-4xl font-bold tracking-tight">{value}</p>
    </article>
  )
}

function EmptyState({ children }) {
  return (
    <div className="rounded-2xl border border-dashed border-slate-300 bg-slate-50 p-6 text-sm font-medium text-slate-600">
      {children}
    </div>
  )
}

function LibrarianDashboard({ dashboard, onReturnBook, returningBorrowingId }) {
  const stats = dashboard.stats || {}
  const activeBorrowings = dashboard.active_borrowings || []
  const overdueMembers = dashboard.overdue_members || []

  return (
    <>
      <section className="grid gap-4 md:grid-cols-3">
        <StatCard label="Total books" value={stats.total_books ?? 0} />
        <StatCard label="Borrowed books" value={stats.total_borrowed_books ?? 0} tone="emerald" />
        <StatCard label="Due today" value={stats.books_due_today ?? 0} tone="amber" />
      </section>

      <section className="mt-10">
        <div className="mb-5 flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.22em] text-blue-600">Borrowed</p>
            <h2 className="mt-2 text-2xl font-bold tracking-tight text-slate-950">Currently borrowed books</h2>
          </div>
          <p className="text-sm text-slate-500">{activeBorrowings.length} book{activeBorrowings.length === 1 ? "" : "s"}</p>
        </div>

        {activeBorrowings.length === 0 ? (
          <EmptyState>No books are currently borrowed.</EmptyState>
        ) : (
          <div className="grid gap-5 lg:grid-cols-2">
            {activeBorrowings.map((borrowing) => (
              <article className="rounded-3xl border border-slate-200 bg-white p-5 shadow-sm" key={borrowing.id}>
                <div className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
                  <div>
                    <h3 className="text-xl font-bold leading-tight text-slate-950">{borrowing.book.title}</h3>
                    <p className="mt-2 text-sm text-slate-600">by {borrowing.book.author}</p>
                  </div>
                  {borrowing.overdue ? (
                    <span className="w-fit rounded-full bg-red-50 px-3 py-1 text-xs font-semibold uppercase tracking-[0.14em] text-red-700">
                      Overdue
                    </span>
                  ) : null}
                </div>

                <button
                  className="mt-5 w-full cursor-pointer rounded-xl bg-blue-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:bg-slate-300 sm:w-auto"
                  disabled={returningBorrowingId === borrowing.id}
                  onClick={() => onReturnBook?.(borrowing)}
                  type="button"
                >
                  {returningBorrowingId === borrowing.id ? "Returning..." : "Mark as returned"}
                </button>

                <dl className="mt-6 grid gap-3 text-sm sm:grid-cols-2 lg:grid-cols-4">
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">Borrowed by</dt>
                    <dd className="mt-1 break-words font-semibold text-slate-800">{borrowing.user.email}</dd>
                  </div>
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">ISBN</dt>
                    <dd className="mt-1 break-words font-semibold text-slate-800">{borrowing.book.isbn}</dd>
                  </div>
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">Borrowed</dt>
                    <dd className="mt-1 font-semibold text-slate-800">{formatDate(borrowing.borrowed_at)}</dd>
                  </div>
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">Due date</dt>
                    <dd className="mt-1 font-semibold text-slate-800">{formatDate(borrowing.due_date)}</dd>
                  </div>
                </dl>
              </article>
            ))}
          </div>
        )}
      </section>

      <section className="mt-10">
        <div className="mb-5 flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.22em] text-blue-600">Overdue</p>
            <h2 className="mt-2 text-2xl font-bold tracking-tight text-slate-950">Members with overdue books</h2>
          </div>
          <p className="text-sm text-slate-500">{overdueMembers.length} member{overdueMembers.length === 1 ? "" : "s"}</p>
        </div>

        {overdueMembers.length === 0 ? (
          <EmptyState>No members have overdue books.</EmptyState>
        ) : (
          <div className="grid gap-5">
            {overdueMembers.map((member) => (
              <article className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm" key={member.id}>
                <div className="border-b border-slate-200 bg-slate-50 p-5">
                  <h3 className="text-lg font-bold text-slate-950">{member.email}</h3>
                  <p className="mt-1 text-sm text-slate-500">
                    {member.overdue_books?.length || 0} overdue book{member.overdue_books?.length === 1 ? "" : "s"}
                  </p>
                </div>

                <div className="divide-y divide-slate-100">
                  {(member.overdue_books || []).map((book) => (
                    <div className="grid gap-3 p-5 sm:grid-cols-[1fr_auto] sm:items-center" key={`${member.id}-${book.id}-${book.due_date}`}>
                      <div>
                        <p className="font-semibold text-slate-950">{book.title}</p>
                        <p className="mt-1 text-sm text-slate-500">by {book.author}</p>
                      </div>
                      <span className="rounded-full bg-red-50 px-4 py-2 text-sm font-semibold text-red-700">
                        Due {formatDate(book.due_date)}
                      </span>
                    </div>
                  ))}
                </div>
              </article>
            ))}
          </div>
        )}
      </section>
    </>
  )
}

function MemberDashboard({ dashboard }) {
  const borrowings = dashboard.borrowings || []
  const overdueBooks = dashboard.overdue_books || []

  return (
    <>
      <section className="grid gap-4 md:grid-cols-3">
        <StatCard label="Borrowed books" value={borrowings.length} />
        <StatCard label="Overdue books" value={overdueBooks.length} tone="amber" />
        <StatCard label="Active account" value="Member" tone="emerald" />
      </section>

      <section className="mt-10">
        <div className="mb-5">
          <p className="text-sm font-semibold uppercase tracking-[0.22em] text-blue-600">Borrowed</p>
          <h2 className="mt-2 text-2xl font-bold tracking-tight text-slate-950">Your current books</h2>
        </div>

        {borrowings.length === 0 ? (
          <EmptyState>You have no borrowed books.</EmptyState>
        ) : (
          <div className="grid gap-5 lg:grid-cols-2">
            {borrowings.map((borrowing) => (
              <article className="rounded-3xl border border-slate-200 bg-white p-5 shadow-sm" key={borrowing.id}>
                <div className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
                  <div>
                    <h3 className="text-xl font-bold leading-tight text-slate-950">{borrowing.book.title}</h3>
                    <p className="mt-2 text-sm text-slate-600">by {borrowing.book.author}</p>
                  </div>
                  {borrowing.overdue ? (
                    <span className="w-fit rounded-full bg-red-50 px-3 py-1 text-xs font-semibold uppercase tracking-[0.14em] text-red-700">
                      Overdue
                    </span>
                  ) : null}
                </div>

                <dl className="mt-6 grid gap-3 text-sm sm:grid-cols-3">
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">ISBN</dt>
                    <dd className="mt-1 break-words font-semibold text-slate-800">{borrowing.book.isbn}</dd>
                  </div>
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">Borrowed</dt>
                    <dd className="mt-1 font-semibold text-slate-800">{formatDate(borrowing.borrowed_at)}</dd>
                  </div>
                  <div className="rounded-xl bg-slate-50 p-3">
                    <dt className="text-slate-500">Due date</dt>
                    <dd className="mt-1 font-semibold text-slate-800">{formatDate(borrowing.due_date)}</dd>
                  </div>
                </dl>
              </article>
            ))}
          </div>
        )}
      </section>

      <section className="mt-10">
        <div className="mb-5">
          <p className="text-sm font-semibold uppercase tracking-[0.22em] text-red-600">Needs attention</p>
          <h2 className="mt-2 text-2xl font-bold tracking-tight text-slate-950">Overdue books</h2>
        </div>

        {overdueBooks.length === 0 ? (
          <EmptyState>No overdue books.</EmptyState>
        ) : (
          <div className="grid gap-4">
            {overdueBooks.map((borrowing) => (
              <article className="flex flex-col gap-3 rounded-2xl border border-red-100 bg-red-50 p-5 sm:flex-row sm:items-center sm:justify-between" key={borrowing.id}>
                <div>
                  <h3 className="font-bold text-red-950">{borrowing.book.title}</h3>
                  <p className="mt-1 text-sm text-red-700">by {borrowing.book.author}</p>
                </div>
                <span className="text-sm font-semibold text-red-800">Due {formatDate(borrowing.due_date)}</span>
              </article>
            ))}
          </div>
        )}
      </section>
    </>
  )
}

export default function DashboardPage() {
  const [dashboard, setDashboard] = useState(null)
  const [isLoading, setIsLoading] = useState(true)
  const [returningBorrowingId, setReturningBorrowingId] = useState(null)
  const [loadError, setLoadError] = useState(null)
  const [toastError, setToastError] = useState(null)
  const [notice, setNotice] = useState(null)

  async function loadDashboard({ displayError = true } = {}) {
    try {
      const data = await fetchDashboard()

      setDashboard(data)
      if (displayError) setLoadError(null)

      return data
    } catch (requestError) {
      if (displayError) {
        if (requestError.response?.status === 401) {
          setLoadError("Please login to view your dashboard.")
        } else {
          setLoadError("Unable to load dashboard. Please try again.")
        }
      }

      throw requestError
    }
  }

  useEffect(() => {
    let isMounted = true

    loadDashboard()
      .catch(() => {})
      .finally(() => {
        if (isMounted) setIsLoading(false)
      })

    return () => {
      isMounted = false
    }
  }, [])

  async function handleReturnBook(borrowing) {
    setReturningBorrowingId(borrowing.id)
    setToastError(null)
    setNotice(null)

    try {
      await returnBook(borrowing.id)
      await loadDashboard({ displayError: false })
      setNotice(`"${borrowing.book.title}" was marked as returned.`)
    } catch (requestError) {
      if (requestError.response?.status === 403) {
        setToastError("Only librarian users can return books.")
      } else {
        setToastError("Unable to return book. Please try again.")
      }
    } finally {
      setReturningBorrowingId(null)
    }
  }

  const isLibrarian = dashboard?.role === "librarian"

  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <NotificationToast message={toastError} onClose={() => setToastError(null)} />
      <NotificationToast message={notice} onClose={() => setNotice(null)} type="success" />

      <main className="mx-auto max-w-6xl rounded-3xl bg-white p-6 shadow-xl sm:p-10">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.25em] text-blue-600">Dashboard</p>
            <h1 className="mt-2 text-3xl font-bold tracking-tight text-slate-950 sm:text-4xl">
              {isLibrarian ? "Library operations" : "My borrowing activity"}
            </h1>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-600">
              {isLibrarian
                ? "Track collection totals, active loans, books due today, and overdue member activity."
                : "Review your borrowed books, due dates, and any overdue items that need attention."}
            </p>
          </div>

          <div className="flex flex-col gap-3 sm:flex-row">
            <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/books">
              Browse books
            </a>
            <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/">
              Back home
            </a>
          </div>
        </div>

        <div className="mt-10">
          {isLoading ? (
            <div className="rounded-2xl border border-slate-200 bg-slate-50 p-6 text-sm font-medium text-slate-600">
              Loading dashboard...
            </div>
          ) : loadError ? (
            <div className="rounded-2xl border border-amber-200 bg-amber-50 p-6 text-sm text-amber-800">
              <p className="font-semibold">{loadError}</p>
              {loadError.includes("login") ? (
                <a className="mt-4 inline-block rounded-xl bg-amber-600 px-5 py-3 font-semibold text-white transition hover:bg-amber-700" href="/login">
                  Login
                </a>
              ) : null}
            </div>
          ) : isLibrarian ? (
            <LibrarianDashboard dashboard={dashboard} onReturnBook={handleReturnBook} returningBorrowingId={returningBorrowingId} />
          ) : (
            <MemberDashboard dashboard={dashboard} />
          )}
        </div>
      </main>
    </div>
  )
}
