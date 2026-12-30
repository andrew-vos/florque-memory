# ChatGPT Custom GPT setup

ChatGPT runs in OpenAI's cloud and talks to external tools over HTTPS OpenAPI 3.1 Actions. The `<1.5 MB` static `mem` binary serves both the visual web app and a dynamic OpenAPI 3.1 server (`GET /openapi.json` and `POST /v1/tools/<tool_name>` with optional `Authorization: Bearer <token>`) directly from one executable, with no Python wrapper or sidecar files.

## Step 1: Expose `mem` over HTTPS

Choose either a local tunnel on your machine or a tiny cloud container.

### Option A: Local tunnel in one command

Start `mem serve` with a bearer token and expose port `8420` through Cloudflare Quick Tunnel (or Tailscale Funnel):

```sh
export MEMORY_API_TOKEN="$(openssl rand -hex 24)"
echo "Bearer token for ChatGPT: $MEMORY_API_TOKEN"

# Terminal 1: serves visual UI + /openapi.json + /v1/tools/*
mem serve --port 8420 --token "$MEMORY_API_TOKEN"

# Terminal 2: creates an HTTPS URL (e.g. https://random-words.trycloudflare.com)
cloudflared tunnel --url http://127.0.0.1:8420
```

### Option B: ~1 MB `FROM scratch` cloud container (`fly.toml`)

Deploy the static Linux `dist/mem` binary inside an empty `FROM scratch` container image that holds only the `mem` file and suspends to $0 when idle:

```sh
# 1. Build static Linux x86_64 binary
make build-linux-musl

# 2. Deploy on Fly.io with a persistent 1 GB volume and Bearer secret
fly launch --config packaging/chatgpt-custom-gpt/fly.toml --no-deploy
fly volumes create florque_memory_data --size 1
fly secrets set MEMORY_API_TOKEN="$(openssl rand -hex 24)"
fly deploy --config packaging/chatgpt-custom-gpt/fly.toml
```

Your endpoint will be live at `https://<your-app>.fly.dev`, and opening `https://<your-app>.fly.dev/` in a browser loads the visual memory map.

## Step 2: Connect your Custom GPT in 30 seconds

1. Open [chatgpt.com/gpts/editor](https://chatgpt.com/gpts/editor) and select **Configure**.
2. Set the name to `Florque Memory Assistant` and paste [`CUSTOM_GPT_INSTRUCTIONS.md`](./CUSTOM_GPT_INSTRUCTIONS.md) into **Instructions**.
3. Click **Create new action**, choose **API Key** with **Auth Type: Bearer**, and paste your `MEMORY_API_TOKEN`.
4. Click **Import from URL**, enter `https://<your-endpoint>/openapi.json`, and click **Import**. ChatGPT loads `brief_context`, `diverge_options`, `pivot_direction`, `search_memory`, `get_context`, `remember_entity`, `remember_batch`, `complete_work_item`, `link_entities`, `validate_memory`, and `configure_memory_space` typed to your active schema.
5. Click **Create** and choose **Only me** or **Anyone with the link**.

## Built-in OpenAPI REST endpoints

| Endpoint | Auth | Purpose |
|---|---|---|
| `GET /openapi.json` | Public or Bearer | Dynamic OpenAPI 3.1.0 specification matching your active types, enums, and `configure_memory_space` |
| `POST /v1/tools/brief_context` | Bearer (when `--token` is set) | Compact `<350`-token hybrid search + 1-hop decisions/risks + `stale_docs` drift check |
| `POST /v1/tools/diverge_options` | Bearer | Anti-reskin creative divergence masking `soft` ADRs into `anti_anchors` and assigning orthogonal structural mechanism axes |
| `POST /v1/tools/pivot_direction` | Bearer | Conversational direction pivot marking conflicting `soft` decisions `superseded` (with 1-step `undo`) |
| `POST /v1/tools/search_memory` | Bearer | Hybrid BM25, subword cosine, and 1-hop graph search |
| `POST /v1/tools/get_context` | Bearer | Containment chain to root, children, inherited goals, and cross-domain links |
| `POST /v1/tools/remember_entity` | Bearer | Validated single-node upsert (`proposed` draft or enforced `active` / `done`) |
| `POST /v1/tools/remember_batch` | Bearer | Atomic multi-node and link upsert in one request |
| `POST /v1/tools/link_entities` | Bearer | Directed edge upsert with cardinality and rule checks |
| `POST /v1/tools/unlink_entities` | Bearer | Edge removal checked against required-link rules |
| `POST /v1/tools/validate_memory` | Bearer | Full-graph rule, grounding, and cycle audit |
| `POST /v1/tools/configure_memory_space` | Bearer | Plain-English space creation or extension from five starter templates or custom JSON types |
