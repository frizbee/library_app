import { resolveRoute } from "./routes"

export default function App() {
  const { Page, params } = resolveRoute(window.location.pathname)

  return <Page params={params} />
}
