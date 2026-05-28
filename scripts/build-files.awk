#!/usr/bin/awk -f
# Reads final.txt (cat|name|desc|url|stars|lang)
# Writes one md per category into REPODIR/categories/
# Writes REPODIR/README.md with TOC by count desc
# Requires REPODIR var (set via -v REPODIR=...)
BEGIN { FS = "|" }
{
  cat = $1
  count[cat]++
  rows[cat,count[cat]] = $0
}
END {
  if (REPODIR == "") { print "REPODIR not set" > "/dev/stderr"; exit 1 }
  catdir = REPODIR "/categories"
  system("mkdir -p \"" catdir "\"")

  # cat name -> friendly title map (manual touch-ups)
  titles["react"]="React (incl. Next.js, Remix, hooks, state, forms)"
  titles["react-native"]="React Native & Expo"
  titles["flutter-dart"]="Flutter & Dart"
  titles["mobile-native"]="Mobile Native (iOS/Swift & Android/Kotlin)"
  titles["frontend-frameworks-other"]="Other Web Frameworks (Vue, Svelte, Angular, Astro)"
  titles["ai-llm-ml"]="AI / LLMs / ML"
  titles["ai-dev-tools-agents"]="AI Dev Tools, Coding Agents & MCP"
  titles["maps-geo-gis"]="Maps, Geo & GIS"
  titles["3d-webgl-graphics"]="3D, WebGL & Graphics"
  titles["animation-motion"]="Animation & Motion"
  titles["audio-video-media"]="Audio, Video & Media"
  titles["databases"]="Databases & ORMs"
  titles["backend-baas-cms"]="Backend, BaaS & Headless CMS"
  titles["devops-infra"]="DevOps & Infrastructure"
  titles["self-hosted"]="Self-Hosted Apps (SaaS alternatives, media servers, notes)"
  titles["comm-chat"]="Chat, Comms & Messaging"
  titles["frontend-design"]="Frontend Design (CSS, UI components, icons & fonts)"
  titles["dev-tooling"]="Dev Tooling (build, test, CLI, editors)"
  titles["node-runtime"]="Node, Deno, Bun & Runtimes"
  titles["api-tooling"]="API Tooling (GraphQL, gRPC, REST, OpenAPI)"
  titles["security-web3"]="Security, Auth & Web3"
  titles["learning-awesome"]="Learning & Awesome Lists"
  titles["docs-templates"]="Docs, Templates & Document Tooling"
  titles["lang-ecosystems"]="Language Ecosystems (Rust, Go, Python, C/C++)"
  titles["misc"]="Misc & Triage (unsorted)"
  titles["charts-dataviz"]="Charts & Data Viz"

  # Sort cats by count desc
  n = 0
  for (c in count) { n++; arr[n] = sprintf("%08d\t%s", count[c], c) }
  for (i=1;i<=n;i++) for (j=i+1;j<=n;j++) if (arr[i]<arr[j]) { tmp=arr[i]; arr[i]=arr[j]; arr[j]=tmp }

  # README
  readme = REPODIR "/README.md"
  printf "" > readme
  print "# awesome-immanewel" >> readme
  print "" >> readme
  print "> My curated GitHub stars, grouped by category. Personal index — public so you can browse." >> readme
  print "" >> readme
  print "[![License: CC0-1.0](https://img.shields.io/badge/License-CC0_1.0-lightgrey.svg)](LICENSE)" >> readme
  print "" >> readme
  total = 0; for (c in count) total += count[c]
  print "**Total:** " total " stars across " n " categories." >> readme
  print "" >> readme
  print "## Categories" >> readme
  print "" >> readme
  for (i=1;i<=n;i++) {
    split(arr[i], parts, "\t"); c=parts[2]; cnt=parts[1]+0
    title = (c in titles) ? titles[c] : c
    printf "- [%s](categories/%s.md) — %d repos\n", title, c, cnt >> readme
  }
  print "" >> readme
  print "## Contributing" >> readme
  print "" >> readme
  print "This is a personal index, not a community-maintained awesome list. **Issues welcome** (broken links, miscategorized repos, suggestions). **PRs are closed** — please open an issue instead." >> readme
  print "" >> readme
  print "## How it’s generated" >> readme
  print "" >> readme
  print "Built from `gh api users/immanewel/starred` via the script in `scripts/regenerate.sh`. New stars land in `categories/misc.md` for manual triage." >> readme
  print "" >> readme
  print "## License" >> readme
  print "" >> readme
  print "[CC0 1.0](LICENSE) — public domain. Use freely." >> readme

  # Per-category files
  for (i=1;i<=n;i++) {
    split(arr[i], parts, "\t"); c=parts[2]; cnt=parts[1]+0
    title = (c in titles) ? titles[c] : c
    out = catdir "/" c ".md"
    printf "" > out
    print "# " title >> out
    print "" >> out
    print "_" cnt " repos · sorted by stars desc_" >> out
    print "" >> out
    print "[← back to index](../README.md)" >> out
    print "" >> out

    # collect this cat's rows, sort by stars desc
    m = 0
    for (k=1; k<=count[c]; k++) { m++; cr[m] = rows[c,k] }
    for (p=1;p<=m;p++) for (q=p+1;q<=m;q++) {
      split(cr[p],a,"|"); split(cr[q],b,"|")
      if ((a[5]+0) < (b[5]+0)) { tmp=cr[p]; cr[p]=cr[q]; cr[q]=tmp }
    }
    for (p=1;p<=m;p++) {
      split(cr[p], a, "|")
      name=a[2]; desc=a[3]; url=a[4]; stars=a[5]; lang=a[6]
      if (desc == "") desc = "—"
      # escape pipes in desc for safety in case rendered as table later
      gsub(/\|/, "\\|", desc)
      meta = ""
      if (lang != "") meta = meta " · " lang
      meta = meta " · ★" stars
      printf "- [%s](%s) — %s%s\n", name, url, desc, meta >> out
    }
    print "" >> out
    print "[← back to index](../README.md)" >> out
    delete cr
  }
}
