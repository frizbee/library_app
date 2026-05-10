import { useEffect, useState } from "react"
import BookForm from "../components/BookForm"
import { createBook, currentSession, fetchBook, updateBook } from "../services/api"

export default function BookFormPage({ params }) {
  const isEdit = params.mode === "edit"
  const [book, setBook] = useState(null)
  const [errors, setErrors] = useState({})
  const [isLoading, setIsLoading] = useState(true)
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [accessError, setAccessError] = useState(null)

  useEffect(() => {
    let isMounted = true

    currentSession()
      .then((data) => {
        if (!isMounted) return null

        if (data.user.role !== "librarian") {
          setAccessError("Only librarian users can manage books.")
          return null
        }

        return isEdit ? fetchBook(params.id) : null
      })
      .then((data) => {
        if (!isMounted || !data) return

        setBook(data)
      })
      .catch((requestError) => {
        if (!isMounted) return

        if (requestError.response?.status === 401) {
          setAccessError("Please login as a librarian to manage books.")
        } else if (requestError.response?.status === 404) {
          setAccessError("Book not found.")
        } else {
          setAccessError("Unable to load this page. Please try again.")
        }
      })
      .finally(() => {
        if (isMounted) setIsLoading(false)
      })

    return () => {
      isMounted = false
    }
  }, [isEdit, params.id])

  async function handleSubmit(formData) {
    setErrors({})
    setIsSubmitting(true)

    try {
      if (isEdit) {
        await updateBook(params.id, formData)
      } else {
        await createBook(formData)
      }

      window.location.href = "/books"
    } catch (requestError) {
      if (requestError.response?.status === 422) {
        setErrors(requestError.data.errors || {})
      } else if (requestError.response?.status === 403) {
        setAccessError("Only librarian users can manage books.")
      } else {
        setAccessError("Unable to save book. Please try again.")
      }
    } finally {
      setIsSubmitting(false)
    }
  }

  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <main className="mx-auto max-w-3xl rounded-3xl bg-white p-6 shadow-xl sm:p-10">
        <div className="mb-8 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.25em] text-blue-600">Librarian</p>
            <h1 className="mt-2 text-3xl font-bold tracking-tight text-slate-950 sm:text-4xl">
              {isEdit ? "Edit book" : "Add book"}
            </h1>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-600">
              Manage catalog details for title, author, genre, ISBN, and copy count.
            </p>
          </div>
          <a className="rounded-xl border border-slate-300 px-5 py-3 text-center font-semibold text-slate-800 transition hover:bg-slate-50" href="/books">
            Back to books
          </a>
        </div>

        {isLoading ? (
          <div className="rounded-2xl border border-slate-200 bg-slate-50 p-6 text-sm font-medium text-slate-600">
            Loading...
          </div>
        ) : accessError ? (
          <div className="rounded-2xl border border-amber-200 bg-amber-50 p-6 text-sm text-amber-800">
            <p className="font-semibold">{accessError}</p>
            {accessError.includes("login") ? (
              <a className="mt-4 inline-block rounded-xl bg-amber-600 px-5 py-3 font-semibold text-white transition hover:bg-amber-700" href="/login">
                Login
              </a>
            ) : null}
          </div>
        ) : (
          <BookForm book={book} errors={errors} isSubmitting={isSubmitting} mode={params.mode} onSubmit={handleSubmit} />
        )}
      </main>
    </div>
  )
}
