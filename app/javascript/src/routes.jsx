import BooksPage from "./pages/BooksPage"
import BookFormPage from "./pages/BookFormPage"
import BookDetailsPage from "./pages/BookDetailsPage"
import HomePage from "./pages/HomePage"
import DashboardPage from "./pages/DashboardPage"
import LoginPage from "./pages/LoginPage"
import SignupPage from "./pages/SignupPage"

const routes = {
  "/": HomePage,
  "/books": BooksPage,
  "/dashboard": DashboardPage,
  "/login": LoginPage,
  "/signup": SignupPage,
}

export function resolveRoute(pathname) {
  if (pathname === "/books/new") return { Page: BookFormPage, params: { mode: "create" } }

  const editMatch = pathname.match(/^\/books\/(\d+)\/edit$/)
  if (editMatch) return { Page: BookFormPage, params: { mode: "edit", id: editMatch[1] } }

  const showMatch = pathname.match(/^\/books\/(\d+)$/)
  if (showMatch) return { Page: BookDetailsPage, params: { id: showMatch[1] } }

  return { Page: routes[pathname] || HomePage, params: {} }
}
