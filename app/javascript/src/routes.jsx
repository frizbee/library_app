import BooksPage from "./pages/BooksPage"
import BookFormPage from "./pages/BookFormPage"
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

  return { Page: routes[pathname] || HomePage, params: {} }
}
