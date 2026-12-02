# Math Solver: Web UI, Database & Authentication

My contribution to **Math Solver**, a team project (Intro to CS, Vietnamese-German University) to build a web app where students solve math problems with AI and get step-by-step solutions with properly rendered formulas.

> The full team project lives in a private repository. This repo contains the parts I designed and built: the **web UI**, the **database**, **authentication**, and **access rules**.

## Screenshots
Screenshots of each page (light and dark themes) are in the [`screenshots`](./screenshots) folder:

- [Landing page](./screenshots/landing)
- [Login and register](./screenshots/login+register)
- [Course selection](./screenshots/courses)
- [Chat with math formula rendering](./screenshots/chat)

## Team project
- Goal: students pick a course (e.g. Linear Algebra, Calculus), chat with an AI, and get step-by-step solutions with rendered math formulas.
- Team: [number of members] students at VGU.
- Status: **in development.** The web UI and database are working. [AI integration: describe the current status and who is responsible]

## My role
**Frontend / UI**
- Designed and built the web UI: landing page, login and sign-up, course selection, and a chat interface.
- Rendered math formulas and step-by-step solutions with KaTeX.
- Added light and dark themes with a custom visual style.
- Built using AI-assisted development tools (Claude, Antigravity), guided by my own design decisions and written specs.

**Database and security**
- Designed the PostgreSQL schema on Supabase.
- Implemented email/password authentication (Supabase Auth).
- Applied Row Level Security (RLS) so each user can access only their own data.
- Set up a Storage bucket for images attached to chats.
- Tested the access rules and shared database access with teammates without giving out admin access.

## Features
- Landing page with a project introduction
- Sign up and login with email and password
- [Other finished features, e.g. forgot password, username, rename/delete chats. Delete any line that is not done yet.]
- Course selection page after login (e.g. Linear Algebra, Calculus)
- Chat screen with formula rendering (KaTeX)
- Image upload in chat (Supabase Storage)
- Light and dark themes

## Database design
Four tables:

| Table | Purpose |
|-------|---------|
| `profiles` | [description: user information] |
| `courses` | [description: available courses] |
| `chats` | [description: a user's conversation within a course] |
| `messages` | [description: messages inside each chat] |

Relationships: [e.g. a user has many chats; a chat belongs to one course and has many messages]

The full schema and policies are in [`database/schema.sql`](./database/schema.sql).

## Security: Row Level Security
Every table has RLS enabled. The policies make sure that:
- A signed-in user can read and write only their own rows.
- Anonymous (not signed-in) requests are rejected.

How I tested it:
1. Created two accounts and confirmed neither could see the other's chats.
2. Sent requests without signing in to `chats`, `messages`, and `profiles`, and confirmed they returned **401**.

## Project structure
```
.
├── frontend/
│   ├── index.html
│   ├── script.js
│   └── style.css
├── database/
│   └── schema.sql
├── screenshots/
│   ├── landing/
│   ├── login-register/
│   ├── courses/
│   └── chat/
├── .env.example
└── README.md
```
<!-- Adjust to match your real folder layout. -->

## Tech
HTML, CSS, JavaScript, KaTeX, PostgreSQL, Supabase (Auth, Row Level Security, Storage)

## Setup
1. Create a Supabase project.
2. Run `database/schema.sql` in the Supabase SQL Editor.
3. Create a Storage bucket named `chat-images`.
4. In `frontend/script.js`, set your own Supabase project URL and public (anon) key.
5. Open `frontend/index.html` in a browser, or serve the folder with any static server.

> Never commit real secrets. Only the public anon key belongs in client code, and never the `service_role` key.

## What I learned
- Designing a relational schema and its relationships for a chat app.
- Why access control should live in the database (RLS), not only in the frontend.
- Testing security rules with multiple users and unauthenticated requests.
- Turning design ideas into working UI by writing clear specs for AI coding tools and reviewing the result.
