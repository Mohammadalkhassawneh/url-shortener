# URL Shortener

A simple URL shortening service built with Ruby on Rails. Takes long URLs and converts them into short, shareable links.

**Live Demo:** https://url-shortener-bs05.onrender.com

## Prerequisites

- Ruby 3.0 or higher
- PostgreSQL
- Bundler

## Setup

```bash
# Install dependencies
bundle install

# Create and set up database
rails db:create db:migrate

# Run the server
rails server
```

The server will start on `http://localhost:3000`

## API Documentation

### Encode a URL

Shortens a long URL into a compact version.

**Endpoint:** `POST /encode`

**Request:**
```json
{
  "url": "https://codesubmit.io/library/react"
}
```

**Response:**
```json
{
  "short_url": "http://localhost:3000/1",
  "short_code": "1"
}
```

### Decode a URL

Retrieves the original URL from a shortened link.

**Endpoint:** `POST /decode`

**Request:**
```json
{
  "short_url": "http://localhost:3000/1"
}
```

**Response:**
```json
{
  "original_url": "https://codesubmit.io/library/react"
}
```

### Redirect

Automatically redirects to the original URL when accessing a short code.

**Endpoint:** `GET /:short_code`

Example: Visiting `http://localhost:3000/1` will redirect to `https://codesubmit.io/library/react`

## Usage Examples

**Shorten a URL:**
```bash
curl -X POST https://url-shortener-bs05.onrender.com/encode \
  -H "Content-Type: application/json" \
  -d '{"url": "https://github.com/Mohammadalkhassawneh/url-shortener"}'
```

**Decode a short URL:**
```bash
curl -X POST https://url-shortener-bs05.onrender.com/decode \
  -H "Content-Type: application/json" \
  -d '{"short_url": "https://url-shortener-bs05.onrender.com/1"}'
```

**Visit in browser:**
```
https://url-shortener-bs05.onrender.com/1
```
(Automatically redirects to the original URL)

## Testing

Run the test suite:

```bash
bundle exec rspec
```

All tests should pass, covering:
- URL encoding and decoding
- Validation and error handling
- Redirect functionality
- Edge cases and integration tests

## How It Works

**Base62 Encoding:** The service uses a base62 encoding scheme (0-9, a-z, A-Z) to convert sequential database IDs into short codes. This provides up to 56 billion unique combinations with just 6 characters.

**Process:**
1. When a URL is submitted, the system checks if it already exists
2. If it exists, returns the existing short code (deduplication)
3. If new, generates the next sequential ID and encodes it to base62
4. Stores the mapping in PostgreSQL with proper indexes for fast lookups

**Features:**
- Duplicate detection (same URL always gets same short code)
- Database-backed persistence (survives server restarts)
- Collision handling via database uniqueness constraints
- Fast lookups using indexed queries

## Implementation Notes

- **Framework:** Rails 8 API-only mode
- **Database:** PostgreSQL with indexed columns
- **Testing:** RSpec with comprehensive test coverage
- **Encoding:** Custom base62 implementation for URL-safe short codes

## Scalability Notes

**Current Approach:**
- Sequential ID generation (simple, guaranteed unique)
- Single database instance
- No caching layer

**Known Trade-offs:**
- **Predictability:** Sequential IDs make short codes enumerable (1, 2, 3...)
- **Single point of failure:** One database handles all reads/writes
- **No rate limiting:** Open to potential abuse

**Scaling Options:**
- Add Redis caching for frequently accessed URLs
- Implement read replicas for decode operations
- Switch to random ID generation or add obfuscation for security
- Add rate limiting (rack-attack gem)
- Use distributed ID generation (Snowflake) for horizontal scaling

The current implementation prioritizes simplicity and correctness over premature optimization.
