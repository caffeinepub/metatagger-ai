# MetaTagger AI

## Current State
New project. No existing application files.

## Requested Changes (Diff)

### Add
- Landing page with hero, features, how-it-works, and footer sections
- Auth system: user signup, login, session token management
- Protected dashboard with blog content submission form
- Protected results page showing AI analysis output
- Backend: user registration, login, session management, content analysis logic

### Modify
- N/A (new project)

### Remove
- N/A (new project)

## Implementation Plan

### Backend (Motoko)
1. User record type: id, username, email, hashedPassword
2. Session type: token, userId, createdAt, expiresAt
3. Registration: validate unique email, hash password (simple hash), store user, return session token
4. Login: lookup by email, verify password, generate session token, return token + user info
5. Session validation: lookup token, check expiry, return user or 401 error
6. Logout: remove session token
7. Content analysis function (pure logic, no external AI):
   - Input: text content + session token
   - Authenticate via token
   - Word count -> read time (words / 200, round up)
   - Keyword extraction: tokenize, filter stop words, count frequency, return top 5
   - Category classification: match keyword sets to categories (Technology, Business, Health, Education, Lifestyle, Finance, Other)
   - Tag generation: expand keyword list with related terms, produce 8-15 tags
   - Summary: extract first 2-3 meaningful sentences
   - SEO title: construct from top keywords
   - Confidence score: heuristic based on content length and keyword density
8. All protected endpoints return #err("Unauthorized") for invalid/missing tokens

### Frontend (React + TypeScript)
1. Routing: Landing (/), Login (/login), Signup (/signup), Dashboard (/dashboard), Results (/results)
2. Auth context: store session token in localStorage, provide login/logout/user state
3. Protected route component: redirect to /login if not authenticated
4. Landing page: nav, hero, social proof strip, how-it-works (3 steps), core features (4 cards), dashboard preview, footer
5. Auth pages: clean forms for signup/login with error handling
6. Dashboard: textarea for blog content, submit button, loading state
7. Results page: display all analysis fields with appropriate styling (tag chips, keyword list, read time badge, summary block, SEO title, confidence meter, category badge)
