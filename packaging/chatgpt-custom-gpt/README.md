# ChatGPT Custom GPT Setup (Built-In `/openapi.json` Inside Single `mem` Binary)

Because ChatGPT runs in OpenAI's cloud, it connects to external tools over HTTPS **OpenAPI 3.1 Actions**.

The single `<1.5 MB` static `mem` binary includes **both** the 4-Lens Web Studio and a dynamic OpenAPI 3.1 Actions server (`GET /openapi.json` + `POST /v1/tools/<tool_name>` with optional `Authorization: Bearer <token>`) out of the box — zero Python, zero FastAPI wrappers, zero sidecar files.

---

## Step 1: Expose Your Single `mem` Binary Over HTTPS (Pick A or B)

### Option A: Zero-Deploy Local Tunnel (Fastest Personal Setup — 1 Command)

Run `mem serve` locally with a bearer token and expose it via Cloudflare Quick Tunnel (or Tailscale Funnel):

```sh
export MEMORY_API_TOKEN="$(openssl rand -hex 24)"
echo "Bearer token for ChatGPT: $MEMORY_API_TOKEN"

# Terminal 1 — starts Studio UI + /openapi.json + /v1/tools/* from the single binary
mem serve --port 8420 --token "$MEMORY_API_TOKEN"

# Terminal 2 — instant HTTPS URL (e.g. https://random-words.trycloudflare.com)
cloudflared tunnel --url http://127.0.0.1:8420
```

### Option B: ~1 MB `FROM scratch` Cloud Container (`fly.toml`)

Deploy the static Linux `dist/mem` binary directly inside an empty `FROM scratch` container (literally 1 file in the container image, zero OS packages, suspends to $0 when idle):

```sh
# 1. Build static Linux x86_64 binary
make build-linux

# 2. Launch on Fly.io with a persistent volume and Bearer secret
fly launch --config packaging/chatgpt-custom-gpt/fly.toml --no-deploy
fly volumes create florque_memory_data --size 1
fly secrets set MEMORY_API_TOKEN="$(openssl rand -hex 24)"
fly deploy --config packaging/chatgpt-custom-gpt/fly.toml
```

Your HTTPS endpoint is now live at `https://<your-app>.fly.dev` (and visiting `https://<your-app>.fly.dev/` in a browser opens the live 4-Lens Florque Studio!).

---

## Step 2: Connect ChatGPT Custom GPT in 30 Seconds

1. Open **[chatgpt.com/gpts/editor](https://chatgpt.com/gpts/editor)** and click **Configure**.
2. **Name**: `Florque Memory Assistant`
3. **Instructions**: Copy and paste the contents of [`CUSTOM_GPT_INSTRUCTIONS.md`](./CUSTOM_GPT_INSTRUCTIONS.md).
4. Scroll down and click **Create new action**:
   - **Authentication**: Select **API Key** → **Auth Type: Bearer** → paste your `MEMORY_API_TOKEN`.
   - **Schema**: Click **Import from URL** and enter:
     ```text
     https://<your-endpoint>/openapi.json
     ```
   - Click **Import**. ChatGPT automatically discovers `search_memory`, `get_context`, `remember_entity`, `remember_batch`, `link_entities`, `validate_memory`, and `configure_memory_space` typed directly to your active memory schema!
5. Click **Create** (set visibility to **Only me** or **Anyone with the link**).

---

## Built-In OpenAPI REST Contract Served by `mem`

| Endpoint | Auth | Description |
|---|---|---|
| `GET /openapi.json` | Public or Bearer | Dynamically generated OpenAPI 3.1.0 specification reflecting active schema types, enums, and `configure_memory_space` |
| `POST /v1/tools/search_memory` | Bearer (when `--token` / `MEMORY_API_TOKEN` set) | Hybrid BM25 + subword RRF + 1-hop graph context search |
| `POST /v1/tools/get_context` | Bearer | Full root containment ancestry, children, inherited goals, and cross-domain bridges |
| `POST /v1/tools/remember_entity` | Bearer | Validated single-node upsert (`proposed` draft or enforced `active`/`done`) |
| `POST /v1/tools/remember_batch` | Bearer | Atomic topological multi-node + link upsert in one request |
| `POST /v1/tools/link_entities` | Bearer | Directed edge creation with cardinality & rule validation |
| `POST /v1/tools/unlink_entities` | Bearer | Edge removal guarded against required-link rules |
| `POST /v1/tools/validate_memory` | Bearer | Full-graph rule, grounding, and cycle audit |
| `POST /v1/tools/configure_memory_space` | Bearer | Zero-YAML space creation/extension from 5 starter templates or friendly JSON types |
