#!/usr/bin/awk -f
# Reads stars.txt (name|desc|url|stars|lang), emits cat|name|desc|url|stars|lang
# First matching rule wins (single primary category).
# Text is normalized: lowercased, non-alphanumerics -> space, padded with spaces -> word matching via index()
BEGIN { FS = "|"; OFS = "|" }

function w(needle) { return index(t, " " needle " ") > 0 }
function any2(a, b)                    { return w(a) || w(b) }
function any3(a, b, c)                 { return w(a) || w(b) || w(c) }
function any4(a, b, c, d)              { return w(a) || w(b) || w(c) || w(d) }
function any5(a, b, c, d, e)           { return w(a) || w(b) || w(c) || w(d) || w(e) }

{
  raw = tolower($1 " " $2)
  t = " " raw " "
  gsub(/[^a-z0-9]+/, " ", t)
  lang = $5
  cat = ""

  # ---- mobile (priority) ----
  if      (any3("react native", "expo", "reactnative"))                                cat = "react-native"
  else if (w("flutter") || w("dart") || w("getx") || w("riverpod") || lang=="Dart")    cat = "flutter-dart"
  else if (lang=="Swift" || any5("ios", "swiftui", "xcode", "macos", "watchos") || w("tvos") || w("appkit") || w("uikit")) cat = "ios-swift-mac"
  else if (lang=="Kotlin" || w("android") || w("jetpack") || w("compose multiplatform")) cat = "android-kotlin"

  # ---- web frameworks ----
  else if (any5("react", "nextjs", "next js", "remix", "gatsby") || w("preact") || w("jsx") || w("jotai") || w("zustand") || w("react server")) cat = "react"
  else if (w("svelte") || w("sveltekit"))                                              cat = "svelte"
  else if (any3("vue", "nuxt", "vuetify") || w("pinia"))                               cat = "vue"
  else if (w("angular") || w("ngrx"))                                                  cat = "angular"
  else if (any5("astro", "htmx", "solidjs", "qwik", "fresh") || w("solid"))            cat = "web-frameworks-other"

  # ---- AI: split coding tools from LLM ecosystem ----
  else if (any5("mcp", "claude code", "cursor", "copilot", "opencode") || any5("agent", "agents", "agentic", "ralph", "evalite") || w("aider") || w("cline") || w("continue dev")) cat = "ai-dev-tools-agents"
  else if (any5("llm", "gpt", "openai", "anthropic", "claude") || any5("gemini", "mistral", "llama", "rag", "langchain") || any5("embedding", "embeddings", "prompt", "deepseek", "grok") || w("whisper") || w("stable diffusion") || w("ollama") || w("vllm") || w("ai") || w("chatbot") || w("inference")) cat = "ai-llm-models"
  else if (any5("tensorflow", "pytorch", "sklearn", "scikit", "numpy") || any4("pandas", "jupyter", "kaggle", "nlp") || w("machine learning") || w("deep learning") || w("computer vision") || w("ml") || lang=="Jupyter Notebook") cat = "ml-data-science"

  # ---- geo / 3d / graphics ----
  else if (w("map") || w("maps") || w("leaflet") || w("mapbox") || w("geo") || w("geojson") || w("geotiff") || w("geospatial") || w("gis") || w("shapefile") || w("openstreetmap") || w("osm") || w("cartography") || w("tile") || w("tiles")) cat = "maps-geo-gis"
  else if (any5("three", "threejs", "webgl", "webgpu", "3d") || any4("gltf", "shader", "shaders", "r3f") || w("react three fiber") || w("babylonjs") || w("babylon js") || w("opengl") || w("skia") || w("p5js") || w("canvas")) cat = "3d-webgl-graphics"
  else if (any5("animation", "animations", "lottie", "skottie", "gsap") || w("framer motion") || w("motion") || w("tween") || w("easing") || w("spring") || w("rive")) cat = "animation-motion"

  # ---- media ----
  else if (any5("ffmpeg", "webrtc", "codec", "streaming", "music") || any4("audio", "video", "media", "podcast") || w("sound") || w("voice") || w("spotify") || w("youtube") || w("vlc")) cat = "audio-video-media"
  else if (any5("game", "gamedev", "godot", "unity", "unreal") || w("phaser") || w("pixi") || w("excalibur") || w("melonjs") || w("flame")) cat = "games-gamedev"

  # ---- self-hosted ecosystems ----
  else if (any5("jellyfin", "plex", "stremio", "navidrome", "audiobookshelf") || w("frigate") || w("immich") || w("photoprism")) cat = "self-hosted-media"
  else if (any5("plane", "openproject", "twenty", "leantime", "midday") || any4("kestra", "frappe", "actual budget", "monday") || w("erp") || w("crm") || w("invoicing") || w("project management")) cat = "self-hosted-saas"
  else if (any5("notion", "obsidian", "affine", "gitbook", "outline") || w("open notebook") || w("knowledge base") || w("notes") || w("personal wiki")) cat = "notes-knowledge"
  else if (any5("whatsapp", "telegram", "slack", "discord", "baileys") || w("signal") || w("matrix") || w("rocket chat") || w("mattermost")) cat = "comm-chat"

  # ---- backend / data ----
  else if (any5("appwrite", "supabase", "firebase", "pocketbase", "strapi") || any4("directus", "payload", "sanity", "hasura") || w("nhost") || w("baas") || w("cms") || w("headless cms")) cat = "backend-baas-cms"
  else if (any5("postgres", "postgresql", "sqlite", "mysql", "mongodb") || any5("redis", "duckdb", "database", "orm", "prisma") || any4("drizzle", "sequelize", "typeorm", "cockroach") || w("clickhouse") || w("edgedb") || w("vector db") || w("pgvector")) cat = "databases"

  # ---- infra ----
  else if (any5("docker", "kubernetes", "k8s", "self hosted", "coolify") || any5("terraform", "ansible", "helm", "harbor", "nomad") || any5("nginx", "caddy", "traefik", "vpn", "wireguard") || w("devops") || w("ci cd") || w("argocd") || w("flux") || w("self host") || w("self hosted")) cat = "devops-infra"

  # ---- styling / ui ----
  else if (any5("tailwind", "tailwindcss", "sass", "scss", "css") || w("styled components") || w("emotion") || w("unocss") || w("panda css") || w("stylus")) cat = "css-styling"
  else if (w("design system") || w("component library") || w("widget") || w("widgets") || any5("shadcn", "radix", "chakra", "mantine", "primereact") || any4("primevue", "antd", "material ui", "headless ui")) cat = "ui-components"
  else if (any5("form", "forms", "formik", "yup", "zod") || w("valibot") || w("react hook form") || w("validation")) cat = "forms-validation"
  else if (any5("state management", "redux", "signal", "signals", "reactive") || w("recoil") || w("xstate")) cat = "state-management"

  # ---- tooling ----
  else if (any5("webpack", "vite", "rollup", "esbuild", "turbopack") || any5("parcel", "babel", "swc", "bundler", "monorepo") || w("turborepo") || w("lerna") || w("tsdx") || w("tsup") || w("nx")) cat = "build-bundlers"
  else if (any5("jest", "vitest", "playwright", "cypress", "mocha") || w("storybook") || w("chromatic") || w("tdd") || w("e2e") || w("test") || w("tests") || w("testing")) cat = "testing-qa"
  else if (any5("chart", "charts", "d3", "plot", "visualization") || w("dashboard") || w("echarts") || w("recharts") || w("nivo") || w("observable") || w("graphing")) cat = "charts-dataviz"

  # ---- security / web3 ----
  else if (any5("security", "auth", "oauth", "jwt", "encryption") || w("passkey") || w("vulnerability") || w("pentest") || w("sso") || w("identity")) cat = "security-auth"
  else if (any5("blockchain", "ethereum", "bitcoin", "web3", "nft") || w("solana") || w("smart contract") || w("crypto")) cat = "blockchain-web3"

  # ---- docs / content ----
  else if (any5("docs", "documentation", "mdx", "docusaurus", "mkdocs") || w("markdown") || w("wiki") || w("blog") || w("publishing")) cat = "docs-content"
  else if (any3("awesome", "roadmap", "curriculum") || w("tutorial") || w("books") || w("book") || w("course") || w("cheatsheet") || w("interview") || w("exercism") || w("learn")) cat = "learning-awesome"

  # ---- design assets ----
  else if (any5("icons", "icon", "font", "fonts", "lucide") || any4("feather", "heroicons", "fontawesome", "tabler") || w("emoji")) cat = "icons-fonts"
  else if (any5("template", "templates", "boilerplate", "starter", "scaffold") || w("generator") || w("skeleton")) cat = "templates-starters"

  # ---- runtime / network / docs ----
  else if (w("cli") || w("terminal") || w("shell") || w("tui") || w("command line")) cat = "cli-terminal"
  else if (any5("vscode", "vim", "neovim", "emacs", "jetbrains") || w("sublime") || w("ide") || w("editor")) cat = "editors-ide"
  else if (any5("node", "nodejs", "express", "fastify", "nestjs") || w("deno") || w("bun") || w("hono") || w("elysia")) cat = "node-runtime"
  else if (any5("graphql", "grpc", "trpc", "rest", "openapi") || w("swagger") || w("api") || w("webhook")) cat = "api-tooling"
  else if (any5("pdf", "docx", "xlsx", "excel", "spreadsheet") || w("epub")) cat = "documents-pdf"
  else if (any5("automation", "workflow", "n8n", "zapier", "scheduler") || w("cron") || w("orchestration") || w("productivity")) cat = "productivity-automation"
  else if (w("plugin") || w("extension") || w("chrome extension") || w("browser extension")) cat = "plugins-extensions"
  else if (any3("browser", "chromium", "ladybird") || w("firefox") || w("webview")) cat = "browsers-engines"

  # ---- language fallbacks ----
  else if (lang=="Rust" || w("rust") || w("cargo"))     cat = "rust"
  else if (lang=="Go" || w("golang"))                   cat = "go"
  else if (lang=="Python")                              cat = "python-misc"
  else if (lang=="C++" || lang=="C")                    cat = "cpp-systems"
  else if (lang=="TypeScript" || lang=="JavaScript")    cat = "typescript-js-misc"

  else cat = "unsorted"

  print cat, $1, $2, $3, $4, $5
}
