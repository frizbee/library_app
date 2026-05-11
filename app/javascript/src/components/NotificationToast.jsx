import { useEffect } from "react"

export default function NotificationToast({ message, onClose, type = "error" }) {
  useEffect(() => {
    if (!message) return undefined

    const timeoutId = window.setTimeout(() => {
      onClose?.()
    }, 5000)

    return () => {
      window.clearTimeout(timeoutId)
    }
  }, [message, onClose])

  if (!message) return null

  const styles = type === "success"
    ? "border-green-200 bg-green-50 text-green-800"
    : "border-amber-200 bg-amber-50 text-amber-900"

  return (
    <div className="fixed left-1/2 top-4 z-50 w-[calc(100%-2rem)] max-w-lg -translate-x-1/2 px-0 sm:top-6" role="status">
      <div className={`flex items-start justify-between gap-4 rounded-2xl border p-4 text-sm font-medium shadow-xl ${styles}`}>
        <p>{message}</p>
        <button
          aria-label="Close notification"
          className="cursor-pointer rounded-lg px-2 text-lg leading-none opacity-70 transition hover:opacity-100"
          onClick={onClose}
          type="button"
        >
          x
        </button>
      </div>
    </div>
  )
}
