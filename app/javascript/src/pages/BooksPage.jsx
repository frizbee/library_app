export default function BooksPage() {
  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <main className="mx-auto max-w-5xl rounded-3xl bg-white p-6 shadow-xl sm:p-10">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.25em] text-blue-600">Collection</p>
            <h1 className="mt-2 text-3xl font-bold tracking-tight text-slate-950 sm:text-4xl">Books</h1>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-600">
              Browse page placeholder. API-backed book listing can be connected here next.
            </p>
          </div>
          <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/">
            Back home
          </a>
        </div>
      </main>
    </div>
  )
}
