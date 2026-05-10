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

export function loginUser({ email, password }) {
  return apiRequest("/users/sign_in", {
    method: "POST",
    body: JSON.stringify({ user: { email, password } }),
  })
}

export function logoutUser() {
  return apiRequest("/users/sign_out", { method: "DELETE" })
}

export function fetchBooks(page = 1) {
  return apiRequest(`/api/books?page=${page}`)
}

export async function fetchAllBooks() {
  const books = []
  let page = 1

  while (page) {
    const data = await fetchBooks(page)

    books.push(...data.books)
    page = data.pagination.next_page
  }

  return books
}
