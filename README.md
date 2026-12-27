# Deploy and Host ChromaDB on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/chromadb-server?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=chromadb-server)

[Chroma](https://github.com/chroma-core/chroma) is an open-source vector database for AI apps. It stores embeddings with their documents and metadata, and finds the closest ones by meaning, keyword or filter. This template runs the official server, pinned to release 1.5.9, and lets nobody in without a token.

## About Hosting ChromaDB

- **Closed to strangers.** Chroma 1.x has no login of its own: whoever reaches the address can read, change and delete everything. Here every request needs the token this template generates. Only `/healthz` answers without it, and it says nothing but `ok`.
- **Works with the official clients.** Python, JavaScript and plain HTTP all work. Send the token as `Authorization: Bearer` or `X-Chroma-Token`.
- **Your data stays.** Collections are on a volume and survive redeploys.
- **Writes pause before memory or disk runs out.** Chroma keeps its indexes in memory, and running out in the middle of a write can damage one. This template refuses new writes shortly before that, with a message that says why. Searches and reads go on.
- **A clear page instead of a crash loop.** If the token or the volume is missing, the domain says what to fix.

## Common Use Cases

- Retrieval for a chatbot or an agent (RAG)
- Semantic search over documents, tickets or products
- A shared vector store for LangChain, LlamaIndex and other tools that support Chroma

## Dependencies for ChromaDB Hosting

- None: one service with a volume. Your app creates the embeddings, with a model or an API you choose.

### Deployment Dependencies

- [Chroma on GitHub](https://github.com/chroma-core/chroma)
- [Chroma documentation](https://docs.trychroma.com/)
- [Template source on GitHub](https://github.com/two-workspaces/chromadb-server)

### Implementation Details

**Connect from Python.** `CHROMA_TOKEN` is in the service's **Variables** tab.

```python
import chromadb

client = chromadb.HttpClient(
    host="YOUR-DOMAIN.up.railway.app", port=443, ssl=True,
    headers={"Authorization": "Bearer YOUR_TOKEN"},
)
docs = client.get_or_create_collection("docs")
```

**Connect from JavaScript.**

```js
import { ChromaClient } from "chromadb";

const client = new ChromaClient({
  host: "YOUR-DOMAIN.up.railway.app", port: 443, ssl: true,
  headers: { "x-chroma-token": "YOUR_TOKEN" },
});
```

**Connect from the same Railway project.** Reference `${{ChromaDB.CHROMA_PRIVATE_URL}}` and `${{ChromaDB.CHROMA_TOKEN}}` in your app's variables: the host is the service's private domain, the port is `8000`, and `ssl` is off. If nothing outside Railway needs Chroma, remove its public domain.

**The token opens everything.** There is one token and it has full rights, so keep it on your server and out of web pages and mobile apps. To replace it, change `CHROMA_TOKEN` and redeploy; the old one stops working.

**Memory.** Chroma holds the collections in use in memory. Measured on Railway with vectors of 1,536 dimensions and a short text for each:

| Memory limit | Vectors before writes paused |
| --- | --- |
| 0.5 GB | about 49,000 |
| 1 GB | about 116,000 |

Searches took about 0.06 to 0.2 seconds at both sizes, measured from outside Railway. Import in batches of about 200: batches of 1,000 from eight clients at once left memory in use, and at 0.5 GB writes paused as early as 26,000 vectors. A redeploy frees it. The first search after a redeploy loads the collection, which took about 5 seconds with 49,000 vectors.

Smaller vectors take less: 40,000 with 384 dimensions used 0.18 GB. Almost empty, the service used about 0.05 GB.

**Disk.** Those vectors took about 10 GB per million on the volume. When the volume is almost full, writes pause. Make it larger and redeploy.

**"Error finding id".** If Chroma is killed while it saves an index, some searches in that collection can fail with this message from then on. The records are still there. Copy them to a new collection with `get(limit=500, offset=…, include=["embeddings", "documents", "metadatas"])` and `add`, delete the old collection, and give the new one its name with `modify(name=…)`.

**Backups.** Use [volume backups](https://docs.railway.com/volumes/backups).

**Moving from another Chroma server.** Data written by Chroma 1.0.20 opened without changes. Back up first.

**Version.** Chroma's API answers `1.0.0` as its version whatever the release is.

**Security notices.** Scanners report CVE-2026-45829 for Chroma up to 1.5.9. It is in Chroma's older Python server. This template runs the Rust server, which the report says is not affected.

## Why Deploy ChromaDB on Railway?

Railway gives Chroma an HTTPS address and a private network to the rest of your project, and keeps the data across redeploys. There is no price per vector or query: you pay for the memory, CPU and storage the service uses.

This is an independent community template, not affiliated with Chroma. The wrapper is MIT licensed; Chroma is licensed under Apache 2.0.
