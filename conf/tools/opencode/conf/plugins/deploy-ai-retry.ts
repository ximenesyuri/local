// Transparent retries for Deploy's intermittent "400 Bad Request" responses.
//
// api.deploy.com returns 400 for a small share of otherwise valid requests
// (measured 4-30% on identical bodies, varying over time). OpenCode does not
// retry 4xx by default and its own retry attempts surface as "retrying
// (attempt N)" in the UI, so this plugin retries at the HTTP layer instead:
// it captures the outgoing request, and when the response is a 400 it
// re-issues the request until one succeeds. OpenCode only ever sees the final
// response, so a flaky reply is invisible.
//
// Scope is the deploy-ai provider only. If every attempt still returns 400,
// the last 400 is handed back so OpenCode reports a genuine failure.

import { appendFileSync } from "node:fs"

const MAX_ATTEMPTS = 10
const DELAY_MS = 100
const DEBUG = process.env.DEPLOY_RETRY_DEBUG === "1"
const dbg = (line: string) => {
  if (DEBUG) appendFileSync("/home/yx/tmp/plugin-debug.log", `${new Date().toISOString()} ${line}\n`)
}

type Saved = {
  url: string
  method: string
  headers: Record<string, string>
  body: ArrayBuffer | undefined
}

const inFlight = new Map<string, Saved[]>()

const keyOf = (event: any) => `${event.sessionID}:${event.kind}`

export default {
  id: "deploy-ai-retry",

  async setup(ctx: any) {
    await ctx.session.hook(
      "http.request",
      async (event: any) => {
        try {
          const request: Request = event.request
          const headers = Object.fromEntries(request.headers)
          // Let fetch set these from the body it is given.
          delete headers["content-length"]
          delete headers["host"]
          const body = request.method === "GET" || request.method === "HEAD" ? undefined : await request.clone().arrayBuffer()
          const queue = inFlight.get(keyOf(event))
          const saved = { url: request.url, method: request.method, headers, body }
          if (queue) queue.push(saved)
          else inFlight.set(keyOf(event), [saved])
          dbg(`captured ${request.method} ${request.url} body=${body ? body.byteLength : 0}`)
        } catch (error) {
          dbg(`capture failed: ${error}`)
          console.warn("[deploy-ai-retry] could not capture request", error)
        }
      },
      { providerID: "deploy-ai" },
    )

    await ctx.session.hook(
      "http.response",
      async (event: any) => {
        const queue = inFlight.get(keyOf(event))
        const saved = queue?.shift()
        if (!queue || queue.length === 0) inFlight.delete(keyOf(event))
        dbg(`response status=${event.response?.status} saved=${!!saved}`)
        if (!saved) return

        let response: Response = event.response
        let attempt = 0
        while (response.status === 400 && attempt < MAX_ATTEMPTS) {
          attempt++
          // Exponential backoff: 100ms, 200ms, 400ms, ... capped at 1s. The
          // 400s cluster in short bursts, so backing off quickly shortens the
          // common one-retry case without spending extra dead time up front.
          const delay = Math.min(DELAY_MS * 2 ** (attempt - 1), 1000)
          await new Promise((resolve) => setTimeout(resolve, delay))
          try {
            response = await fetch(saved.url, {
              method: saved.method,
              headers: saved.headers,
              body: saved.body,
              signal: AbortSignal.timeout(300_000),
            })
            dbg(`retry attempt ${attempt} -> ${response.status}`)
            console.warn(`[deploy-ai-retry] upstream 400, attempt ${attempt} -> ${response.status}`)
          } catch (error) {
            console.warn("[deploy-ai-retry] retry request failed", error)
            // Keep retrying: a transient network error must not surface the
            // original 400 to the user. `response` is still the 400, so the
            // loop condition re-enters until MAX_ATTEMPTS or a success.
            continue
          }
        }

        if (response !== event.response) event.response = response
      },
      { providerID: "deploy-ai" },
    )
  },
}
