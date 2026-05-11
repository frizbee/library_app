export function csrfToken() {
  return document.querySelector("meta[name='csrf-token']")?.content
}

export async function apiRequest(path, options = {}) {
  const response = await fetch(path, {
    ...options,
    credentials: "same-origin",
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      "X-CSRF-Token": csrfToken(),
      ...options.headers,
    },
  })

  const contentType = response.headers.get("content-type") || ""
  const data = contentType.includes("application/json") ? await response.json() : null

  if (!response.ok) {
    throw { response, data }
  }

  return data
}

export function currentSession() {
  return apiRequest("/api/session")
}

export function fetchDashboard() {
  return apiRequest("/api/dashboard")
}

export function loginUser({ email, password }) {
  return apiRequest("/users/sign_in", {
    method: "POST",
    body: JSON.stringify({ user: { email, password } }),
  })
}

export function logoutUser() {
  return apiRequest("/users/sign_out", { method: "DELETE" })
}

export function fetchBooks({ page = 1, q = "" } = {}) {
  const params = new URLSearchParams({ page })

  if (q.trim()) params.set("q", q.trim())

  return apiRequest(`/api/books?${params}`)
}

export function fetchBook(id) {
  return apiRequest(`/api/books/${id}`)
}

export function createBook(book) {
  return apiRequest("/api/books", {
    method: "POST",
    body: JSON.stringify({ book }),
  })
}

export function updateBook(id, book) {
  return apiRequest(`/api/books/${id}`, {
    method: "PATCH",
    body: JSON.stringify({ book }),
  })
}

export function deleteBook(id) {
  return apiRequest(`/api/books/${id}`, { method: "DELETE" })
}

export function borrowBook(bookId) {
  return apiRequest("/api/borrowings", {
    method: "POST",
    body: JSON.stringify({ borrowing: { book_id: bookId } }),
  })
}

export function returnBook(borrowingId) {
  return apiRequest(`/api/borrowings/${borrowingId}/return`, { method: "PATCH" })
}
