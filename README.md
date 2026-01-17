# ai-fortress

Single repo implementation for:

- Open WebUI (chat UI)
- LiteLLM (OpenAI-compatible gateway)
- Langfuse (immutable trace/log sink + export)
- Notion MCP proxy shim (URL-based) that logs MCP calls to JSONL

This repo is intentionally minimal and designed to scale to multiple agents.

## Ports

- 8080: Open WebUI
- 4000: LiteLLM (OpenAI-compatible: /v1)
- 3000: Langfuse
- 7331: Notion MCP proxy (http://127.0.0.1:7331/notion)

## Quick start

1) Copy env file

- cp .env.example .env

2) Edit .env

- Set OLLAMA_API_BASE to your local Ollama (example: http://192.168.50.191:11434)
- Generate strong random strings for LANGFUSE_NEXTAUTH_SECRET and LANGFUSE_SALT
- Optionally set OPENAI_API_KEY / GEMINI_API_KEY (Claude later)

Start - 

docker compose up -d

4) Create Langfuse project keys

- Open http://localhost:3000
- Create user
- Create project
- Copy public + secret keys into .env (LANGFUSE_PUBLIC_KEY / LANGFUSE_SECRET_KEY)
- docker compose restart litellm

## Cursor (drop-in replacement for LM Studio server)

Point Cursor at LiteLLM:

- Base URL: http://127.0.0.1:4000/v1
- API key: value of LITELLM_MASTER_KEY
- Model: local-coder

## Open WebUI

- Open http://localhost:8080
- Local models are available via your Ollama
- Cloud models are available via LiteLLM when keys exist

## Notion MCP capture

To capture Notion MCP traffic, change only your Notion entry in mcp.json:

- from: https://mcp.notion.com/mcp
- to:   http://127.0.0.1:7331/notion

All requests/responses are appended to:

- ./logs/notion_mcp_YYYY-MM-DD.jsonl

Bodies are stored base64-encoded and capped by MCP_PROXY_MAX_CAPTURE_BYTES.

## Optional ngrok

To expose LiteLLM to the internet (only if needed):

- docker compose --profile ngrok up -d

Then use the ngrok forwarding URL with /v1.

## Notes

- Only traffic routed through LiteLLM is sent to Langfuse.
- The Notion MCP proxy logs tool calls separately (JSONL). You can later ingest these into governance protocols.
