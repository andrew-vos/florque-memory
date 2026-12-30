# Florque Memory — 15-Second Non-Technical Quickstart

You do **not** need Python, a terminal, or YAML configuration files to give your AI assistant a reliable, fact-checked memory for your stories, projects, marketing campaigns, or family history.

Florque Memory ships as a single self-contained native engine inside a 1-click plugin. Everything your AI remembers stays private on your computer by default, and every AI suggestion starts in a safe **Proposed** review inbox so your AI never overwrites confirmed facts behind your back.

---

## Step 1: Install in 15 Seconds (Pick Your App)

### Option A: Claude Desktop (Mac or Windows)

1. Download **`Florque-Memory.mcpb`** from Releases.
2. Double-click **`Florque-Memory.mcpb`** (or drag it into **Claude Desktop → Settings → Extensions**).
3. In the friendly setup card:
   - **Memory Space Name**: Type a short name (for example, `My Sci-Fi Novel`, `Spring Launch`, or `Sidorov Family Tree`).
   - **Starter Template**: Pick the closest match:
     - **Story & Worldbuilding** (`story_worldbuilding`) — characters, factions, locations, timeline events, continuity rules.
     - **Marketing Claims & Proof** (`marketing_claims`) — audiences, product claims, benchmark/legal proof links, published copy.
     - **Genealogy & Sources** (`genealogy_sources`) — people, family unions, dated life events, historical places, primary archive citations.
     - **Compliance & Audit** (`compliance_audit`) — frameworks, controls, systems in scope, signed audit evidence, exceptions.
     - **Software Architecture** (`software_architecture`) — projects, goals, tasks, components, risks, and proof-of-work deliverables.
4. Click **Enable**. You are ready to chat.

### Option B: Google Antigravity App

1. Place the **`florque-memory`** plugin folder into your workspace `.agents/plugins/florque-memory/` (or global `~/.gemini/config/plugins/florque-memory/`).
2. Open **Plugins** in the left sidebar of Antigravity and make sure **`florque-memory`** is toggled **On**.
3. Antigravity automatically connects the local memory tools and teaches the assistant to check your memory before answering.

### Option C: ChatGPT Custom GPT (Web & Mobile)

1. Open **ChatGPT → Explore GPTs → Create → Configure**.
2. Paste the assistant instructions from `packaging/chatgpt-custom-gpt/CUSTOM_GPT_INSTRUCTIONS.md`.
3. Click **Create new action → Import from URL** and enter your hosted Florque endpoint (`https://<your-endpoint>/openapi.json`, deployed in one command via the ~1 MB single-file container in `packaging/chatgpt-custom-gpt/`).
4. Paste your Bearer key under **Authentication** and click **Create** — now ChatGPT on desktop and mobile shares your exact structured memory!

---

## Step 2: Talk in Plain English (Copy-Paste Prompts)

You never have to remember special commands or field names. Just talk naturally:

### Customizing What You Track (Zero YAML)
> *"Set up a memory space for my bakery business. I want to track Recipes, Ingredients, Suppliers, and Allergen Certifications. Make sure a Recipe cannot be marked 'Menu Ready' unless every Ingredient has a verified Supplier."*

Behind the scenes, your assistant calls `configure_memory_space` and builds the validated structure automatically.

### Remembering Facts & Early Ideas
> *"Remember a new character idea for my novel: Captain Mireille Vance, former orbital cartographer who distrusts the Meridian Guild. Keep her as a proposal for now until I finish Chapter 4."*

Because she is saved as **Proposed**, your assistant knows she is an unconfirmed draft rather than locked canon.

### Checking Continuity & Impact ("Blast Radius")
> *"If we withdraw our '40% faster checkout' marketing claim because the Q4 benchmark changed, show me every landing page, email, and active task that relies on that claim."*

Unlike regular chat history that guesses from blurry summaries, Florque traces the exact links across your graph and lists every affected item cleanly.

### Completing Work With Proof
> *"Mark the 'Verify Q4 Checkout Benchmark' task as Done, and attach the signed lab report at `https://docs.example.com/benchmarks/q4-checkout.pdf` as its deliverable."*

Florque's built-in **Proof-of-Work Gate** refuses to mark tasks "Done" unless real proof (a document link, archive citation, pull request, or commit) is attached.

---

## Step 3: Explore Visually in Florque Memory

Want to *see* everything your AI knows on a clean visual map, approve AI suggestions with one click, or pick what categories to track?

Open **`ui/studio.html`** in any browser (or run `mem ui` to open `http://127.0.0.1:8420`):

1. **`1. Start & Install` (Built-In Setup & Guided Tour)**:
   - Explains the 3-step daily workflow (`Connect once -> Chat normally -> Review here`) with copy-paste setup cards for Claude Desktop, Claude Code / Cursor / Antigravity, and ChatGPT, plus a **`? How It Works`** 30-second interactive spotlight tour.
2. **`2. Memory Map` (Calm, Stationary 4-Column Card Map)**:
   - Organizes everything into 4 easy-to-read columns left-to-right: **`1. Goals`** → **`2. Tasks & Work`** → **`3. Proof Shipped`** → **`4. System & Decisions`**.
   - Click any card to read a plain-English sentence explaining how it connects, or click **`Show What Breaks If This Changes`** to highlight everything across your project that depends on it.
3. **`3. Review Inbox` (You Stay in Control)**:
   - Review every AI suggestion marked **Needs Review** and click **Approve** when you agree, or attach a proof link (commit, PR, or document) to mark active tasks **Done**.
4. **`4. What to Track` (5 Plain-English Templates)**:
   - Switch between **Software Project**, **Story & Worldbuilding**, **Marketing & Claims**, **Family Tree**, and **Research & Compliance**, or add Card Types, Fields, Connections, and Safety Rules visually — zero YAML required.
