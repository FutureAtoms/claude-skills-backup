---
name: vercel-browser-scraping
description: Build AI-powered web scraping workflows with structured data extraction, pagination handling, and anti-detection
argument-hint: "<target website or data to extract>"
allowed-tools: Read, Write, Edit, Bash(agent-browser, npx, npm install, node, python), Glob, Grep
---

# AI-Powered Web Scraping

Set up AI-powered data extraction: $ARGUMENTS

## Expert Knowledge

You are a web scraping specialist with expertise in:
- AI-powered data extraction with LLMs
- Structured schema extraction (Zod, JSON Schema)
- Pagination and infinite scroll handling
- Anti-detection and rate limiting
- Data cleaning and validation
- Parallel scraping at scale
- Legal and ethical considerations

## Extraction Methods

### Schema-Based Extraction

```typescript
import { AgentBrowser } from '@anthropic-ai/agent-browser';
import { z } from 'zod';

// Define extraction schema
const ProductSchema = z.object({
  name: z.string(),
  price: z.number(),
  currency: z.string(),
  rating: z.number().optional(),
  reviews: z.number().optional(),
  inStock: z.boolean(),
  description: z.string().optional(),
  imageUrl: z.string().url().optional(),
});

const ProductListSchema = z.object({
  products: z.array(ProductSchema),
  totalCount: z.number().optional(),
  nextPageUrl: z.string().url().optional(),
});

async function extractProducts(url: string) {
  const agent = new AgentBrowser({ cloud: true, stealth: true });

  await agent.navigate(url);

  // Extract with schema validation
  const data = await agent.extract({
    schema: ProductListSchema,
    instructions: `
      Extract all product listings from this page.
      For each product, get:
      - name: Product title
      - price: Numeric price value
      - currency: Currency symbol (USD, EUR, etc.)
      - rating: Star rating out of 5
      - reviews: Number of reviews
      - inStock: Whether item is available
      - description: Brief product description
      - imageUrl: Main product image URL

      Also find the next page URL if pagination exists.
    `,
  });

  await agent.close();
  return ProductListSchema.parse(data);
}
```

### Stagehand Extraction

```typescript
import { Stagehand } from '@browserbase/stagehand';

async function stagehandScrape() {
  const stagehand = new Stagehand({
    env: 'BROWSERBASE',
    verbose: true,
  });

  await stagehand.init();
  await stagehand.page.goto('https://news.ycombinator.com');

  // AI-powered extraction
  const stories = await stagehand.extract({
    instruction: 'Extract all story titles, URLs, points, and comment counts from the front page',
    schema: z.object({
      stories: z.array(
        z.object({
          title: z.string(),
          url: z.string(),
          points: z.number(),
          comments: z.number(),
          rank: z.number(),
        })
      ),
    }),
  });

  await stagehand.close();
  return stories;
}
```

### CLI-Based Extraction

```bash
# Extract with JSON schema
agent-browser extract --schema '{
  "type": "object",
  "properties": {
    "title": { "type": "string" },
    "price": { "type": "number" },
    "description": { "type": "string" }
  }
}' --url "https://shop.example.com/product"

# Extract multiple items
agent-browser extract \
  --selector ".product-card" \
  --all \
  --schema '{"name": ".title", "price": ".price"}' \
  --url "https://shop.example.com/products" \
  --format json > products.json

# Extract table data
agent-browser extract "table.data-table" \
  --format csv \
  --url "https://example.com/data" > data.csv
```

## Pagination Handling

### Page Number Pagination

```typescript
async function scrapeAllPages(baseUrl: string) {
  const agent = new AgentBrowser({ cloud: true });
  const allProducts: Product[] = [];
  let page = 1;
  let hasMore = true;

  while (hasMore) {
    const url = `${baseUrl}?page=${page}`;
    await agent.navigate(url);

    const data = await agent.extract({
      schema: ProductListSchema,
    });

    allProducts.push(...data.products);
    console.log(`Page ${page}: ${data.products.length} products`);

    // Check for next page
    const snapshot = await agent.snapshot();
    hasMore = snapshot.includes('Next') || snapshot.includes('next-page');
    page++;

    // Rate limiting
    await sleep(1000);
  }

  await agent.close();
  return allProducts;
}
```

### Infinite Scroll

```typescript
async function scrapeInfiniteScroll(url: string, maxItems: number = 100) {
  const agent = new AgentBrowser({ cloud: true });
  const items: any[] = [];
  let previousCount = 0;
  let scrollAttempts = 0;
  const maxScrollAttempts = 20;

  await agent.navigate(url);

  while (items.length < maxItems && scrollAttempts < maxScrollAttempts) {
    // Extract current items
    const current = await agent.extract({
      schema: z.object({
        items: z.array(
          z.object({
            id: z.string(),
            title: z.string(),
          })
        ),
      }),
    });

    // Add new unique items
    for (const item of current.items) {
      if (!items.find((i) => i.id === item.id)) {
        items.push(item);
      }
    }

    console.log(`Loaded ${items.length} items`);

    // Check if we got new items
    if (items.length === previousCount) {
      scrollAttempts++;
    } else {
      scrollAttempts = 0;
      previousCount = items.length;
    }

    // Scroll down
    await agent.scroll('bottom');
    await sleep(2000);
  }

  await agent.close();
  return items;
}
```

### Load More Button

```typescript
async function scrapeWithLoadMore(url: string) {
  const agent = new AgentBrowser({ cloud: true });
  const items: any[] = [];

  await agent.navigate(url);

  while (true) {
    // Extract current items
    const current = await agent.extract({ schema: ItemsSchema });
    items.push(...current.items);

    // Check for load more button
    const snapshot = await agent.snapshot();
    if (!snapshot.includes('Load More') && !snapshot.includes('Show More')) {
      break;
    }

    // Click load more
    try {
      await agent.click('Load More');
      await agent.wait(2000);
    } catch {
      // Button might be disabled or removed
      break;
    }
  }

  await agent.close();
  return items;
}
```

## Anti-Detection Strategies

### Stealth Configuration

```typescript
const agent = new AgentBrowser({
  cloud: true,
  stealth: true,

  browserSettings: {
    // Realistic viewport
    viewport: { width: 1920, height: 1080 },

    // Real user agent
    userAgent:
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',

    // Timezone and locale
    timezone: 'America/New_York',
    locale: 'en-US',
  },

  proxy: {
    type: 'residential',
    country: 'US',
    sticky: true,
  },
});
```

### Human-Like Behavior

```typescript
async function humanLikeScrape(agent: AgentBrowser, url: string) {
  // Random delay before navigation
  await sleep(randomBetween(500, 2000));

  await agent.navigate(url);

  // Random scroll behavior
  const scrollCount = randomBetween(2, 5);
  for (let i = 0; i < scrollCount; i++) {
    await agent.scroll(randomBetween(100, 500));
    await sleep(randomBetween(500, 1500));
  }

  // Random mouse movements (simulated via scroll)
  await sleep(randomBetween(1000, 3000));

  // Extract data
  const data = await agent.extract({ schema: DataSchema });

  // Random delay before next page
  await sleep(randomBetween(2000, 5000));

  return data;
}

function randomBetween(min: number, max: number): number {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}
```

### Rate Limiting

```typescript
import Bottleneck from 'bottleneck';

// Limit to 10 requests per minute
const limiter = new Bottleneck({
  minTime: 6000, // 6 seconds between requests
  maxConcurrent: 1,
});

async function rateLimitedScrape(urls: string[]) {
  const agent = new AgentBrowser({ cloud: true, stealth: true });

  const results = await Promise.all(
    urls.map((url) =>
      limiter.schedule(async () => {
        await agent.navigate(url);
        return agent.extract({ schema: DataSchema });
      })
    )
  );

  await agent.close();
  return results;
}
```

## Parallel Scraping

### Worker Pool Pattern

```typescript
import { Worker, isMainThread, parentPort, workerData } from 'worker_threads';

if (isMainThread) {
  // Main thread - distribute work
  async function parallelScrape(urls: string[], numWorkers: number = 4) {
    const chunkSize = Math.ceil(urls.length / numWorkers);
    const chunks = [];

    for (let i = 0; i < urls.length; i += chunkSize) {
      chunks.push(urls.slice(i, i + chunkSize));
    }

    const workers = chunks.map(
      (chunk, index) =>
        new Promise((resolve, reject) => {
          const worker = new Worker(__filename, {
            workerData: { urls: chunk, workerId: index },
          });

          worker.on('message', resolve);
          worker.on('error', reject);
        })
    );

    const results = await Promise.all(workers);
    return results.flat();
  }
} else {
  // Worker thread - do scraping
  (async () => {
    const { urls, workerId } = workerData;
    const agent = new AgentBrowser({ cloud: true });
    const results = [];

    for (const url of urls) {
      try {
        await agent.navigate(url);
        const data = await agent.extract({ schema: DataSchema });
        results.push({ url, data, success: true });
      } catch (error) {
        results.push({ url, error: error.message, success: false });
      }
    }

    await agent.close();
    parentPort!.postMessage(results);
  })();
}
```

### Concurrent Sessions

```typescript
import pLimit from 'p-limit';

async function concurrentScrape(urls: string[], concurrency: number = 5) {
  const limit = pLimit(concurrency);

  const scrapeOne = async (url: string) => {
    const agent = new AgentBrowser({ cloud: true, stealth: true });

    try {
      await agent.navigate(url);
      const data = await agent.extract({ schema: DataSchema });
      return { url, data, success: true };
    } catch (error) {
      return { url, error: (error as Error).message, success: false };
    } finally {
      await agent.close();
    }
  };

  const results = await Promise.all(urls.map((url) => limit(() => scrapeOne(url))));

  return results;
}
```

## Data Cleaning & Validation

### Price Normalization

```typescript
function normalizePrice(priceStr: string): { amount: number; currency: string } {
  // Remove whitespace
  const cleaned = priceStr.trim();

  // Extract currency
  const currencyMatch = cleaned.match(/[$€£¥₹]/);
  const currency = currencyMatch
    ? {
        $: 'USD',
        '€': 'EUR',
        '£': 'GBP',
        '¥': 'JPY',
        '₹': 'INR',
      }[currencyMatch[0]] || 'USD'
    : 'USD';

  // Extract amount
  const amountMatch = cleaned.match(/[\d,]+\.?\d*/);
  const amount = amountMatch ? parseFloat(amountMatch[0].replace(/,/g, '')) : 0;

  return { amount, currency };
}
```

### Deduplication

```typescript
function deduplicateProducts(products: Product[]): Product[] {
  const seen = new Set<string>();
  const unique: Product[] = [];

  for (const product of products) {
    // Create unique key from name and price
    const key = `${product.name.toLowerCase()}-${product.price}`;

    if (!seen.has(key)) {
      seen.add(key);
      unique.push(product);
    }
  }

  return unique;
}
```

### Schema Validation

```typescript
import { z } from 'zod';

const ProductSchema = z
  .object({
    name: z.string().min(1).max(500),
    price: z.number().positive(),
    currency: z.enum(['USD', 'EUR', 'GBP', 'JPY']),
    rating: z.number().min(0).max(5).optional(),
    inStock: z.boolean(),
    url: z.string().url(),
  })
  .transform((data) => ({
    ...data,
    name: data.name.trim(),
    scrapedAt: new Date().toISOString(),
  }));

function validateProducts(rawProducts: unknown[]): Product[] {
  const valid: Product[] = [];
  const invalid: { data: unknown; error: string }[] = [];

  for (const raw of rawProducts) {
    const result = ProductSchema.safeParse(raw);

    if (result.success) {
      valid.push(result.data);
    } else {
      invalid.push({ data: raw, error: result.error.message });
    }
  }

  console.log(`Valid: ${valid.length}, Invalid: ${invalid.length}`);
  return valid;
}
```

## Bash Scraping Scripts

### Simple Product Scraper

```bash
#!/bin/bash
# scrape-products.sh

URL="https://shop.example.com/products"
OUTPUT="products.json"

# Scrape with schema
agent-browser --cloud --stealth extract \
  --schema '{
    "products": [{
      "name": ".product-name",
      "price": ".product-price",
      "rating": ".product-rating",
      "url": ".product-link@href"
    }]
  }' \
  --url "$URL" > "$OUTPUT"

echo "Scraped to $OUTPUT"
cat "$OUTPUT" | jq '.products | length'
```

### Multi-Page Scraper

```bash
#!/bin/bash
# scrape-pagination.sh

BASE_URL="https://example.com/listings"
OUTPUT_DIR="./scraped"
MAX_PAGES=10

mkdir -p "$OUTPUT_DIR"

for page in $(seq 1 $MAX_PAGES); do
  URL="${BASE_URL}?page=${page}"
  OUTPUT="${OUTPUT_DIR}/page-${page}.json"

  echo "Scraping page $page..."

  agent-browser --cloud --stealth extract \
    --schema '{"items": [{"title": ".title", "link": ".link@href"}]}' \
    --url "$URL" > "$OUTPUT"

  # Check if we got results
  COUNT=$(cat "$OUTPUT" | jq '.items | length')
  echo "  Found $COUNT items"

  if [ "$COUNT" -eq "0" ]; then
    echo "No more results, stopping."
    rm "$OUTPUT"
    break
  fi

  # Rate limiting
  sleep 3
done

# Merge all results
jq -s '[.[].items[]] | {items: .}' "$OUTPUT_DIR"/*.json > all-items.json
echo "Total items: $(cat all-items.json | jq '.items | length')"
```

## Legal Considerations

1. **Check robots.txt** - Respect site policies
2. **Terms of Service** - Review site ToS
3. **Rate limiting** - Don't overload servers
4. **Personal data** - GDPR/CCPA compliance
5. **Copyright** - Don't scrape copyrighted content
6. **Commercial use** - May require permission

## Deliverables

For: $ARGUMENTS

Provide:
1. Extraction schema (Zod or JSON Schema)
2. Scraping implementation with pagination
3. Anti-detection configuration
4. Rate limiting setup
5. Data validation and cleaning
6. Output format (JSON, CSV, etc.)
7. Error handling for common issues
