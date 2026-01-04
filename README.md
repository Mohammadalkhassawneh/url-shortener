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

**Collision Problem & Solution:**

The collision problem is a fundamental challenge in URL shorteners: how do you ensure unique short codes at scale?

Our approach uses **sequential IDs with base62 encoding**, which completely eliminates collisions:
- Database auto-increment IDs are guaranteed unique
- Base62 encoding (62^6 = 56 billion combinations) provides massive headroom
- Database uniqueness constraint on `short_code` as a safety net

**Why this works:**
- Simple and deterministic
- No collision checks needed
- Fast generation (no retry loops)
- Predictable capacity planning

**Trade-offs:**
- **Predictability:** Sequential codes are enumerable (1, 2, 3...) - anyone can discover all URLs
- **Exposing metrics:** Short codes reveal how many URLs you have
- **Horizontal scaling limitation:** Single database counter doesn't distribute well

**Alternative approaches for scale:**

1. **Random Generation**
   - Generate random 6-character codes
   - Check database for collision
   - Retry if collision found
   - More secure but slower (requires DB lookups)

3. **Distributed ID Generation**
   - Allocate ID ranges to each server
   - Each server generates IDs independently
   - Time-based component + machine ID + sequence


**Scaling path for this implementation:**
- **< 10K URLs:** Current approach is perfect
- **< 100M URLs:** Switch to random generation with bloom filters
- **> 100M URLs:** Distributed ID generation (Snowflake pattern)

## Security Considerations

**Identified Attack Vectors:**

1. **URL Enumeration**
   - **Risk:** Sequential IDs let attackers discover all shortened URLs by trying 1, 2, 3...
   - **Impact:** Privacy breach, exposes all user data
   - **Mitigation:** Add obfuscation, use random IDs, or implement access controls

2. **Malicious URL Shortening**
   - **Risk:** Users can shorten phishing or malware URLs
   - **Impact:** Service becomes vector for attacks
   - **Mitigation:** URL validation, blacklist checking, content scanning, reputation APIs

3. **Open Redirect Vulnerability**
   - **Risk:** Shortened URLs redirect without destination validation
   - **Impact:** Phishing attacks using trusted domain
   - **Mitigation:** Implement redirect warnings, validate destination protocols

4. **Denial of Service (DoS)**
   - **Risk:** No rate limiting on encode endpoint
   - **Impact:** Attacker can spam millions of URLs, exhaust database
   - **Mitigation:** Rate limiting (rack-attack gem), IP throttling, API keys

5. **Database Exhaustion**
   - **Risk:** Unlimited URL storage with no expiration
   - **Impact:** Disk space exhaustion, degraded performance
   - **Mitigation:** Implement TTL/expiration, cleanup jobs, storage quotas

6. **SQL Injection**
   - **Risk:** User input in database queries
   - **Impact:** Database compromise, data theft
   - **Mitigation:** ✅ Already protected - Rails uses parameterized queries by default

9. **Redirect Loop**
   - **Risk:** Shortened URL points to itself or creates loop
   - **Impact:** Browser crash
   - **Mitigation:** Detect and block self-references

**Priority fixes for production:**
1. Rate limiting (highest priority)
3. Malicious URL detection
4. Authentication/API keys
5. Monitoring and alerting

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
