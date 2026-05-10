import { resolveRoute } from "./routes"

export default function App() {
  const Page = resolveRoute(window.location.pathname)

  return <Page />
}
