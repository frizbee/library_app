export default function BookCard({ book, canBorrow = false, canManage = false, isBorrowing = false, onBorrow, onDelete }) {
  const availableCopies = book.available_copies ?? book.total_copies

  return (
    <article className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:border-blue-200 hover:shadow-lg">
      <div className="grid gap-0 sm:grid-cols-[150px_1fr]">
        <div className="bg-slate-900 p-4">
          <div className="mx-auto aspect-[2/3] max-w-[150px] overflow-hidden rounded-xl bg-slate-800 shadow-lg ring-1 ring-white/10">
            <img
            alt={book.title ? `${book.title} cover` : "Book cover"}
            className="h-full w-full object-cover"
            loading="lazy"
            src={`https://picsum.photos/240/360?random=${book.id ?? 1}`}
            />
          </div>
        </div>

        <div className="flex flex-col justify-between p-5">
          <div>
            <div className="flex items-start justify-between gap-4">
              <div>
                    <h2 className="text-xl font-bold leading-tight text-slate-950">
                      <a className="transition hover:text-blue-700" href={`/books/${book.id}`}>
                        {book.title}
                      </a>
                    </h2>
                <p className="mt-2 text-sm text-slate-600">by {book.author}</p>
                {canBorrow ? (
                  <button
                    className="mt-4 cursor-pointer rounded-xl bg-blue-600 px-4 py-2 text-sm font-semibold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:bg-slate-300"
                    disabled={isBorrowing || availableCopies <= 0}
                    onClick={() => onBorrow?.(book)}
                    type="button"
                  >
                    {availableCopies <= 0 ? "Unavailable" : isBorrowing ? "Borrowing..." : "Borrow book"}
                  </button>
                ) : null}
              </div>
              <span className="shrink-0 rounded-full bg-blue-50 px-3 py-1 text-xs font-semibold text-blue-700">
                {book.genre}
              </span>
            </div>
            {canManage ? (
              <div className="mt-4 flex flex-col gap-2 sm:flex-row">
                <a className="rounded-xl border border-slate-300 px-4 py-2 text-center text-sm font-semibold text-slate-800 transition hover:bg-slate-50" href={`/books/${book.id}/edit`}>
                  Edit book
                </a>
                <button
                  className="cursor-pointer rounded-xl border border-red-200 px-4 py-2 text-sm font-semibold text-red-700 transition hover:bg-red-50"
                  onClick={() => onDelete?.(book)}
                  type="button"
                >
                  Delete book
                </button>
              </div>
            ) : null}
          </div>

          <dl className="mt-6 grid grid-cols-2 gap-3 text-sm">
            <div className="rounded-xl bg-slate-50 p-3">
              <dt className="text-slate-500">ISBN</dt>
              <dd className="mt-1 break-words font-semibold text-slate-800">{book.isbn}</dd>
            </div>
            <div className="rounded-xl bg-slate-50 p-3">
              <dt className="text-slate-500">Copies</dt>
              <dd className="mt-1 font-semibold text-slate-800">{availableCopies} available</dd>
            </div>
          </dl>

          <a className="mt-4 inline-block text-sm font-semibold text-blue-700 transition hover:text-blue-900" href={`/books/${book.id}`}>
            View details
          </a>
        </div>
      </div>
    </article>
  )
}
