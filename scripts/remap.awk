#!/usr/bin/awk -f
# Remap heuristic-v2 cats into final 25-cat taxonomy
BEGIN {
  FS = "|"; OFS = "|"
  m["ios-swift-mac"]="mobile-native"
  m["android-kotlin"]="mobile-native"
  m["vue"]="frontend-frameworks-other"
  m["svelte"]="frontend-frameworks-other"
  m["angular"]="frontend-frameworks-other"
  m["web-frameworks-other"]="frontend-frameworks-other"
  m["ai-llm-models"]="ai-llm-ml"
  m["ml-data-science"]="ai-llm-ml"
  m["self-hosted-saas"]="self-hosted"
  m["self-hosted-media"]="self-hosted"
  m["notes-knowledge"]="self-hosted"
  m["css-styling"]="frontend-design"
  m["ui-components"]="frontend-design"
  m["icons-fonts"]="frontend-design"
  m["build-bundlers"]="dev-tooling"
  m["testing-qa"]="dev-tooling"
  m["cli-terminal"]="dev-tooling"
  m["editors-ide"]="dev-tooling"
  m["security-auth"]="security-web3"
  m["blockchain-web3"]="security-web3"
  m["docs-content"]="docs-templates"
  m["documents-pdf"]="docs-templates"
  m["templates-starters"]="docs-templates"
  m["rust"]="lang-ecosystems"
  m["go"]="lang-ecosystems"
  m["python-misc"]="lang-ecosystems"
  m["cpp-systems"]="lang-ecosystems"
  m["typescript-js-misc"]="misc"
  m["unsorted"]="misc"
  m["games-gamedev"]="misc"
  m["productivity-automation"]="misc"
  m["plugins-extensions"]="misc"
  m["browsers-engines"]="misc"
  m["forms-validation"]="react"
  m["state-management"]="react"
}
{
  if ($1 in m) $1 = m[$1]
  print
}
