import { useState } from "react"
import { loginUser } from "../services/api"

const authFields = {
  login: [
    { id: "email", label: "Email", type: "email", placeholder: "member@example.com" },
    { id: "password", label: "Password", type: "password", placeholder: "Password123" },
  ],
  signup: [
    { id: "email", label: "Email", type: "email", placeholder: "reader@example.com" },
    { id: "password", label: "Password", type: "password", placeholder: "Password123" },
    { id: "password_confirmation", label: "Confirm password", type: "password", placeholder: "Password123" },
  ],
}

export default function AuthForm({ mode }) {
  const isSignup = mode === "signup"
  const [error, setError] = useState(null)
  const [isSubmitting, setIsSubmitting] = useState(false)
  const title = isSignup ? "Create your account" : "Welcome back"
  const description = isSignup
    ? "Register as a library member and start exploring available books."
    : "Login to continue to your library account."

  async function handleSubmit(event) {
    event.preventDefault()

    if (isSignup) {
      window.location.href = "/"
      return
    }

    const formData = new FormData(event.currentTarget)
    setError(null)
    setIsSubmitting(true)

    try {
      await loginUser({
        email: formData.get("email"),
        password: formData.get("password"),
      })

      window.location.href = "/"
    } catch (requestError) {
      setError(requestError.data?.error || "Unable to login with those credentials")
    } finally {
      setIsSubmitting(false)
    }
  }

  return (
    <div className="min-h-screen bg-slate-100 px-4 py-8 sm:px-6 lg:px-8">
      <main className="mx-auto grid min-h-[calc(100vh-4rem)] max-w-6xl overflow-hidden rounded-3xl bg-white shadow-xl lg:grid-cols-[1fr_0.9fr]">
        <section className="hidden bg-slate-950 p-10 text-white lg:flex lg:flex-col lg:justify-between">
          <a className="text-sm font-semibold text-slate-300 hover:text-white" href="/">
            Library App
          </a>
          <div>
            <p className="mb-4 text-sm uppercase tracking-[0.35em] text-blue-300">Digital library</p>
            <h1 className="text-5xl font-bold leading-tight">A focused space for readers and librarians.</h1>
            <p className="mt-6 max-w-md text-lg leading-8 text-slate-300">
              Browse collections, track borrowing, and keep library operations simple.
            </p>
          </div>
          <p className="text-sm text-slate-400">Secure access for members and librarians.</p>
        </section>

        <section className="flex items-center justify-center p-6 sm:p-10">
          <div className="w-full max-w-md">
            <a className="mb-10 inline-block text-sm font-semibold text-slate-500 hover:text-slate-900 lg:hidden" href="/">
              Library App
            </a>
            <div className="mb-8">
              <h2 className="text-3xl font-bold tracking-tight text-slate-950 sm:text-4xl">{title}</h2>
              <p className="mt-3 text-sm leading-6 text-slate-600">{description}</p>
            </div>

            <form className="space-y-5" onSubmit={handleSubmit}>
              {error ? (
                <p className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700">
                  {error}
                </p>
              ) : null}

              {authFields[mode].map((field) => (
                <label className="block" htmlFor={field.id} key={field.id}>
                  <span className="mb-2 block text-sm font-medium text-slate-800">{field.label}</span>
                  <input
                    className="w-full rounded-xl border border-slate-300 bg-white px-4 py-3 text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-100"
                    id={field.id}
                    name={field.id}
                    placeholder={field.placeholder}
                    required
                    type={field.type}
                  />
                </label>
              ))}

              <button className="w-full cursor-pointer rounded-xl bg-blue-600 px-4 py-3 font-semibold text-white transition hover:bg-blue-700 focus:outline-none focus:ring-4 focus:ring-blue-200 disabled:cursor-not-allowed disabled:bg-blue-300" disabled={isSubmitting} type="submit">
                {isSubmitting ? "Please wait..." : isSignup ? "Create account" : "Login"}
              </button>
            </form>

            <p className="mt-6 text-center text-sm text-slate-600">
              {isSignup ? "Already have an account?" : "Need an account?"}{" "}
              <a className="font-semibold text-blue-700 hover:text-blue-900" href={isSignup ? "/login" : "/signup"}>
                {isSignup ? "Login" : "Sign up"}
              </a>
            </p>
          </div>
        </section>
      </main>
    </div>
  )
}
