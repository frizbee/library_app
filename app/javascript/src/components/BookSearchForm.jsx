import { useEffect, useState } from "react"

export default function BookSearchForm({ isLoading, onSubmit, query }) {
  const [value, setValue] = useState(query)

  useEffect(() => {
    setValue(query)
  }, [query])

  function handleSubmit(event) {
    event.preventDefault()
    onSubmit(value)
  }

  return (
    <form className="mt-8 rounded-2xl border border-slate-200 bg-slate-50 p-4" onSubmit={handleSubmit}>
      <label className="block" htmlFor="book-search">
        <span className="mb-2 block text-sm font-medium text-slate-800">Search books</span>
        <div className="flex flex-col gap-3 sm:flex-row">
          <input
            className="min-w-0 flex-1 rounded-xl border border-slate-300 bg-white px-4 py-3 text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-100"
            id="book-search"
            name="q"
            onChange={(event) => setValue(event.target.value)}
            placeholder="Search by title, author, or genre"
            type="search"
            value={value}
          />
          <button
            className="cursor-pointer rounded-xl bg-blue-600 px-6 py-3 font-semibold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:bg-blue-300"
            disabled={isLoading}
            type="submit"
          >
            Search
          </button>
        </div>
      </label>
    </form>
  )
}
