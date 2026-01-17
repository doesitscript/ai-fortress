This repo implements the capture layer for the ingestion system:

- LLM calls: Cursor/Open WebUI -> LiteLLM -> providers -> Langfuse
- Notion MCP tool calls: Cursor -> notion-mcp-proxy -> Notion MCP -> JSONL logs

Governance promotion remains a separate step (protocol runs) and should reference raw truth captured here.
