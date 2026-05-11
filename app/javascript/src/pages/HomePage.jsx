import { useEffect, useState } from "react"
import { currentSession, logoutUser } from "../services/api"

export default function HomePage() {
  const [user, setUser] = useState(null)
  const [isLoadingSession, setIsLoadingSession] = useState(true)

  useEffect(() => {
    let isMounted = true

    currentSession()
      .then((data) => {
        if (isMounted) setUser(data.user)
      })
      .catch(() => {
        if (isMounted) setUser(null)
      })
      .finally(() => {
        if (isMounted) setIsLoadingSession(false)
      })

    return () => {
      isMounted = false
    }
  }, [])

  function handleLogout(event) {
    event.preventDefault()

    logoutUser().finally(() => {
      window.location.href = "/"
    })
  }

  return (
    <div className="min-h-screen bg-slate-950 px-6 py-10 text-white sm:px-8">
      <main className="mx-auto flex min-h-[calc(100vh-5rem)] max-w-5xl flex-col items-center justify-center text-center">
        <p className="mb-4 rounded-full border border-white/15 px-4 py-2 text-sm text-slate-300">
          Library Management System
        </p>
        <h1 className="max-w-3xl text-4xl font-bold tracking-tight sm:text-6xl">
          Organize books, members, and borrowing with clarity.
        </h1>
        <p className="mt-6 max-w-2xl text-base leading-7 text-slate-300 sm:text-lg">
          {user
            ? `Signed in as ${user.email}. Continue browsing the library or logout when you are done.`
            : "Sign in to manage your library account or create a new member profile."}
        </p>
        <div className="mt-8 flex w-full flex-col gap-3 sm:w-auto sm:flex-row">
          {isLoadingSession ? (
            <span className="rounded-xl bg-white/10 px-6 py-3 font-semibold text-slate-200">
              Checking session...
            </span>
          ) : user ? (
            <>
              <a className="rounded-xl bg-white px-6 py-3 font-semibold text-slate-950 transition hover:bg-slate-200" href="/dashboard">
                Dashboard
              </a>
              <a className="rounded-xl border border-white/20 px-6 py-3 font-semibold text-white transition hover:bg-white/10" href="/users/sign_out" onClick={handleLogout}>
                Logout
              </a>
            </>
          ) : (
            <>
              <a className="rounded-xl bg-white px-6 py-3 font-semibold text-slate-950 transition hover:bg-slate-200" href="/login">
                Login
              </a>
              <a className="rounded-xl border border-white/20 px-6 py-3 font-semibold text-white transition hover:bg-white/10" href="/signup">
                Create account
              </a>
            </>
          )}
          <a className="rounded-xl border border-white/20 px-6 py-3 font-semibold text-white transition hover:bg-white/10" href="/books">
            Browse books
          </a>
        </div>
      </main>
    </div>
  )
}
