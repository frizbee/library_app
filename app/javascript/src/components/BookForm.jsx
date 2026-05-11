import { useEffect, useState } from "react"

const emptyBook = {
  title: "",
  author: "",
  genre: "",
  isbn: "",
  total_copies: "",
}

const fields = [
  { id: "title", label: "Title", placeholder: "The Silent Archive", type: "text" },
  { id: "author", label: "Author", placeholder: "Miriam Hale", type: "text" },
  { id: "genre", label: "Genre", placeholder: "Literary Fiction", type: "text" },
  { id: "isbn", label: "ISBN", placeholder: "9780143127741", type: "text" },
  { id: "total_copies", label: "Total copies", placeholder: "5", type: "number" },
]

export default function BookForm({ book, errors = {}, isSubmitting, mode, onSubmit }) {
  const [formData, setFormData] = useState(emptyBook)
  const isEdit = mode === "edit"

  useEffect(() => {
    setFormData({ ...emptyBook, ...(book || {}) })
  }, [book])

  function handleChange(event) {
    const { name, value } = event.target

    setFormData((currentData) => ({ ...currentData, [name]: value }))
  }

  function handleSubmit(event) {
    event.preventDefault()

    onSubmit({
      ...formData,
      total_copies: Number.parseInt(formData.total_copies, 10),
    })
  }

  return (
    <form className="space-y-5" onSubmit={handleSubmit}>
      <div className="grid gap-5 sm:grid-cols-2">
        {fields.map((field) => (
          <label className={field.id === "title" ? "block sm:col-span-2" : "block"} htmlFor={field.id} key={field.id}>
            <span className="mb-2 block text-sm font-medium text-slate-800">{field.label}</span>
            <input
              className="w-full rounded-xl border border-slate-300 bg-white px-4 py-3 text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-100"
              id={field.id}
              min={field.type === "number" ? "0" : undefined}
              name={field.id}
              onChange={handleChange}
              placeholder={field.placeholder}
              required
              type={field.type}
              value={formData[field.id] ?? ""}
            />
            {errors[field.id] ? (
              <span className="mt-2 block text-sm font-medium text-red-600">{errors[field.id].join(", ")}</span>
            ) : null}
          </label>
        ))}
      </div>

      <div className="flex flex-col-reverse gap-3 pt-2 sm:flex-row sm:items-center sm:justify-between">
        <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/books">
          Cancel
        </a>
        <button
          className="cursor-pointer rounded-xl bg-blue-600 px-6 py-3 font-semibold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:bg-blue-300"
          disabled={isSubmitting}
          type="submit"
        >
          {isSubmitting ? "Saving..." : isEdit ? "Update book" : "Create book"}
        </button>
      </div>
    </form>
  )
}
