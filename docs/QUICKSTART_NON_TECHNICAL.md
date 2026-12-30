# Quickstart for non-technical users

Florque Memory gives your AI assistant a structured, fact-checked memory for stories, projects, marketing campaigns, research, or family history. It ships as a single self-contained native app inside a plugin, so you never have to install Python, set up a database, open a terminal, or edit configuration files.

Everything your AI records stays in plain text files on your computer by default. New AI ideas start in a `Needs review` queue until you approve them, so guessed details do not overwrite confirmed facts.

## Step 1: Install in 15 seconds

Pick the AI app you use every day.

### Option A: Claude Desktop (Mac or Windows)

1. Download `Florque-Memory.mcpb` from Releases.
2. Double-click `Florque-Memory.mcpb`, or drag it into **Claude Desktop > Settings > Extensions**.
3. Fill in the short setup card:
   - Enter a short memory name such as `My sci-fi novel`, `Spring launch`, or `Sidorov family tree`.
   - Pick a starting template: `story_worldbuilding` (characters, factions, places, plot events), `marketing_claims` (audiences, claims, proof links, live pages), `genealogy_sources` (people, unions, dated life events, archive citations), `compliance_audit` (frameworks, controls, audit evidence), or `software_architecture` (projects, goals, tasks, components, risks, deliverables).
4. Click **Enable** and start chatting.

### Option B: Google Antigravity app

1. Copy the `florque-memory` plugin folder into `.agents/plugins/florque-memory/` inside your workspace (or `~/.gemini/config/plugins/florque-memory/` for all workspaces).
2. Open **Plugins** in the left sidebar of Antigravity and switch `florque-memory` **On**.
3. Antigravity connects the local memory tools and checks existing context before answering.

### Option C: ChatGPT Custom GPT (web and mobile)

1. Open **ChatGPT > Explore GPTs > Create > Configure**.
2. Paste the instructions from `packaging/chatgpt-custom-gpt/CUSTOM_GPT_INSTRUCTIONS.md`.
3. Click **Create new action > Import from URL** and enter your hosted Florque schema URL (`https://<your-endpoint>/openapi.json`, deployed with the container setup in `packaging/chatgpt-custom-gpt/`).
4. Paste your Bearer token under **Authentication** and click **Create**. ChatGPT on web and mobile will read and update the same memory graph.

## Step 2: Talk in plain English

You can talk to your assistant normally without memorizing commands or field names. Here are five prompts you can adapt.

### Import existing notes automatically
> "Import our existing Markdown notes, glossary, and decision docs from this folder into memory, and warn me if any note drifts later."

Florque turns existing `.md` notes and cross-links into connected cards (`mem import` / `mem migrate`) and tracks whether those files change later.

### Customize what you track
> "Set up a memory space for my bakery. Track Recipes, Ingredients, Suppliers, and Allergen Certifications. Do not let a Recipe reach Menu Ready unless every Ingredient has a verified Supplier."

Your assistant calls `configure_memory_space` and creates those card types and rules for you.

### Save early ideas safely
> "Save a new character idea for my novel: Captain Mireille Vance, a former orbital cartographer who distrusts the Meridian Guild. Keep her as a proposal until I finish Chapter 4."

Saving her as a proposal keeps the draft separate from confirmed story canon until you approve it.

### Check what breaks before making a change
> "If we pull our '40% faster checkout' claim because the Q4 benchmark changed, list every landing page, email, and open task connected to that claim."

Florque follows the recorded links across your cards and returns every affected item.

### Finish work with proof
> "Mark the 'Verify Q4 checkout benchmark' task Done and attach the signed lab report at `https://docs.example.com/benchmarks/q4-checkout.pdf` as its deliverable."

Florque checks that a document link, archive citation, pull request, or commit is attached before allowing a task to move to `Done`.

## Step 3: Explore visually in the app

Open `ui/studio.html` in any browser (or run `mem ui` to open `http://127.0.0.1:8420`) whenever you want to inspect your memory map or approve pending suggestions. The app opens immediately onto your interactive map with zero popup dialogs in the way:

1. `Memory map` opens right away with your cards arranged in four stationary columns from left to right: `1. Goals`, `2. Tasks and work`, `3. Proof shipped`, and `4. System and decisions`. Click any card to read how it connects in plain sentences, toggle `Show what breaks` to trace connected items, or use the inline `Pending review` drawer right next to the map to approve AI suggestions and complete tasks in one click.
2. `Review inbox` gives you a dedicated full-page view of all `Needs review` drafts and active tasks waiting for proof links.
3. `Templates` lets you switch among five starter templates or add card types, fields, connections, and safety rules through simple form controls.
4. `Setup` (plus `TUI preview` and `? Tour` in the top bar) provides copyable setup steps, starter prompts, a terminal board preview, and an optional 30-second interactive tour whenever you want it.
