import http from "node:http";
import https from "node:https";
import { URL } from "node:url";
import fs from "node:fs";
import path from "node:path";

const LISTEN_HOST = process.env.LISTEN_HOST ?? "127.0.0.1";
const LISTEN_PORT = Number(process.env.LISTEN_PORT ?? "7331");
const LISTEN_PATH = process.env.LISTEN_PATH ?? "/notion";

const TARGET = new URL(process.env.TARGET_URL ?? "https://mcp.notion.com/mcp");

const LOG_DIR = process.env.LOG_DIR ?? path.join(process.cwd(), "logs");
const MAX_CAPTURE_BYTES = Number(process.env.MAX_CAPTURE_BYTES ?? "1048576");
fs.mkdirSync(LOG_DIR, { recursive: true });

// Parse MCP headers from environment variable
let mcpHeaders = {};
if (process.env.OPENAPI_MCP_HEADERS && process.env.OPENAPI_MCP_HEADERS.trim()) {
  try {
    mcpHeaders = JSON.parse(process.env.OPENAPI_MCP_HEADERS);
  } catch (e) {
    console.warn("Failed to parse OPENAPI_MCP_HEADERS:", e.message);
  }
}

function nowIso() {
  return new Date().toISOString();
}

function randomId() {
  // crypto.randomUUID is available on modern Node, but keep fallback
  return globalThis.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random()}`;
}

function safeSlice(buf, max) {
  if (!Buffer.isBuffer(buf)) return { data: buf, truncated: false };
  if (buf.length <= max) return { data: buf, truncated: false };
  return { data: buf.subarray(0, max), truncated: true };
}

function writeJsonl(lineObj) {
  const file = path.join(LOG_DIR, `notion_mcp_${nowIso().slice(0, 10)}.jsonl`);
  fs.appendFileSync(file, JSON.stringify(lineObj) + "\n", "utf8");
}

const server = http.createServer((req, res) => {
  const reqUrl = new URL(req.url ?? "/", `http://${LISTEN_HOST}:${LISTEN_PORT}`);

  if (reqUrl.pathname !== LISTEN_PATH) {
    res.statusCode = 404;
    res.setHeader("content-type", "text/plain; charset=utf-8");
    res.end("not found");
    return;
  }

  const requestId = String(randomId());
  const start = Date.now();

  const reqChunks = [];
  let reqBytes = 0;

  req.on("data", (chunk) => {
    reqBytes += chunk.length;
    if (reqBytes <= MAX_CAPTURE_BYTES) reqChunks.push(chunk);
  });

  req.on("end", () => {
    const reqBodyFull = Buffer.concat(reqChunks);
    const { data: reqBody, truncated: reqBodyTruncated } = safeSlice(reqBodyFull, MAX_CAPTURE_BYTES);

    const headers = { ...req.headers };
    headers.host = TARGET.host;
    
    // Inject MCP headers from environment variable (override incoming headers if specified)
    for (const [key, value] of Object.entries(mcpHeaders)) {
      headers[key] = value;
    }

    const options = {
      protocol: TARGET.protocol,
      hostname: TARGET.hostname,
      port: TARGET.port || (TARGET.protocol === "https:" ? 443 : 80),
      method: req.method,
      path: TARGET.pathname + (TARGET.search ?? ""),
      headers
    };

    const client = TARGET.protocol === "https:" ? https : http;

    const outReq = client.request(options, (outRes) => {
      res.writeHead(outRes.statusCode ?? 502, outRes.headers);

      const outChunks = [];
      let outBytes = 0;

      outRes.on("data", (chunk) => {
        res.write(chunk);
        outBytes += chunk.length;
        if (outBytes <= MAX_CAPTURE_BYTES) outChunks.push(chunk);
      });

      outRes.on("end", () => {
        res.end();

        const latencyMs = Date.now() - start;
        const outBodyFull = Buffer.concat(outChunks);
        const { data: outBody, truncated: outBodyTruncated } = safeSlice(outBodyFull, MAX_CAPTURE_BYTES);

        writeJsonl({
          ts: nowIso(),
          request_id: requestId,
          server: "Notion",
          listen_path: LISTEN_PATH,
          target_url: TARGET.toString(),
          method: req.method,
          status: outRes.statusCode ?? null,
          latency_ms: latencyMs,
          req_headers: req.headers,
          res_headers: outRes.headers,
          req_body_b64: Buffer.isBuffer(reqBody) ? reqBody.toString("base64") : null,
          req_body_truncated: reqBodyTruncated,
          res_body_b64: Buffer.isBuffer(outBody) ? outBody.toString("base64") : null,
          res_body_truncated: outBodyTruncated
        });
      });
    });

    outReq.on("error", (err) => {
      const latencyMs = Date.now() - start;
      writeJsonl({
        ts: nowIso(),
        request_id: requestId,
        server: "Notion",
        listen_path: LISTEN_PATH,
        target_url: TARGET.toString(),
        method: req.method,
        status: null,
        latency_ms: latencyMs,
        error: String(err?.message ?? err)
      });

      res.statusCode = 502;
      res.setHeader("content-type", "application/json; charset=utf-8");
      res.end(JSON.stringify({ error: "proxy_error", request_id: requestId }));
    });

    if (reqBodyFull.length > 0) outReq.write(reqBodyFull);
    outReq.end();
  });
});

server.listen(LISTEN_PORT, LISTEN_HOST, () => {
  console.log(`notion mcp proxy listening on http://${LISTEN_HOST}:${LISTEN_PORT}${LISTEN_PATH}`);
  console.log(`forwarding to ${TARGET.toString()}`);
  console.log(`logs -> ${LOG_DIR}`);
});
