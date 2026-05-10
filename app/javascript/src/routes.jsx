import BooksPage from "./pages/BooksPage"
import HomePage from "./pages/HomePage"
import LoginPage from "./pages/LoginPage"
import SignupPage from "./pages/SignupPage"

const routes = {
  "/": HomePage,
  "/books": BooksPage,
  "/login": LoginPage,
  "/signup": SignupPage,
}

export function resolveRoute(pathname) {
  return routes[pathname] || HomePage
}
