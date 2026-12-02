# Math Solver: Web UI, Database & Authentication

My contribution to **Math Solver**, a team project (Intro to CS, Vietnamese-German University) to build a web app where students solve math problems with AI and get step-by-step solutions with properly rendered formulas.

> The full team project lives in a private repository. This repo contains the parts I designed and built: the **web UI**, the **database**, **authentication**, and **access rules**.

## Screenshots
Screenshots of each page (light and dark themes) are in the [`screenshots`](./screenshots) folder:

- [Landing page](./screenshots/landing)
- [Login and register](./screenshots/login-register)
- [Course selection](./screenshots/courses)
- [Chat with math formula rendering](./screenshots/chat)

## Team project
- Goal: students pick a course (e.g. Linear Algebra, Calculus), chat with an AI, and get step-by-step solutions with rendered math formulas.
- Team: 5 students at VGU.
- Status: **working.** The web UI, database, and AI solver are integrated in the team repository. The AI component was built by a teammate, who fine-tuned a pretrained model. This repo contains only my parts (web UI, database, authentication).

## My role
**Frontend / UI**
- Designed and built the web UI: landing page, login and sign-up, course selection, and a chat interface.
- Rendered math formulas and step-by-step solutions with KaTeX.
- Added light and dark themes with a custom visual style.
- Built using AI-assisted development tools (Claude, Antigravity), guided by my own design decisions and written specs.

**Database and security**
- Designed the PostgreSQL schema on Supabase (4 tables with foreign keys and indexes).
- Implemented email/password authentication (Supabase Auth), with a database trigger that creates a profile automatically on sign-up.
- Applied Row Level Security (RLS) so each user can access only their own data.
- Wrote SQL functions to support login with a username and account deletion.
- Set up a Storage bucket for chat images, with an upload policy limited to each user's own folder.
- Tested the access rules and shared database access with teammates without giving out admin access.

## Features
- Landing page with a project introduction
- Sign up and login with email and password
- [Other finished features, e.g. login with username, forgot password, delete account, rename/delete chats. Delete any line that is not done yet.]
- Course selection page after login (e.g. Linear Algebra, Calculus)
- Chat screen with formula rendering (KaTeX)
- Image upload in chat (Supabase Storage)
- Light and dark themes

## Database design
Four tables:

| Table | Purpose |
|-------|---------|
| `profiles` | One profile per user, linked to Supabase Auth (`auth.users`). Created automatically by a trigger when a user signs up. |
| `courses` | Courses a user studies (e.g. Linear Algebra, Calculus). Each course belongs to one user. |
| `chats` | A chat session. Belongs to a user and, optionally, to a course. |
| `messages` | Messages inside a chat. Each has a role (`user` or `ai`), text, and optional image references. |

Relationships:
- A user (`profiles`) has many `courses` and many `chats`.
- A course has many `chats`. Deleting a course keeps its chats (`course_id` becomes null).
- A chat has many `messages`. Deleting a chat deletes its messages.
- Deleting a user deletes their profile, courses, chats, and messages (cascade).

SQL files, run in this order:
1. [`database/schema.sql`](./database/schema.sql): tables, indexes, and the sign-up trigger
2. [`database/policies.sql`](./database/policies.sql): Row Level Security policies and storage policy
3. [`database/functions.sql`](./database/functions.sql): username login and account deletion helpers

## Security: Row Level Security
Every table has RLS enabled. The policies make sure that:
- A signed-in user can read and write only their own rows.
- Messages are accessible only through chats the user owns.
- Anonymous (not signed-in) requests to the tables are rejected.
- Images can be uploaded only into the user's own folder in the `chat-images` bucket.

How I tested it:
1. Created two accounts and confirmed neither could see the other's chats.
2. Sent requests without signing in to `chats`, `messages`, and `profiles`, and confirmed they returned **401**.

### Known limitations
- The username-login helper `email_for_username` can be called without signing in, because the lookup happens before login. This means someone could find the email linked to a known username. A production version should move this lookup into a server-side function (for example a Supabase Edge Function) with rate limiting.

## Project structure
```
.
├── frontend/
│   ├── index.html
│   ├── script.js
│   └── style.css
├── database/
│   ├── schema.sql
│   ├── policies.sql
│   └── functions.sql
├── screenshots/
│   ├── landing/
│   ├── login-register/
│   ├── courses/
│   └── chat/
├── .env.example
└── README.md
```

## Tech
HTML, CSS, JavaScript, KaTeX, PostgreSQL, Supabase (Auth, Row Level Security, Storage)

## Setup
1. Create a Supabase project.
2. In the Supabase SQL Editor, run `database/schema.sql`, then `database/policies.sql`, then `database/functions.sql`.
3. In Storage, create a bucket named `chat-images`.
4. In `frontend/script.js`, set your own Supabase project URL and public (anon) key.
5. Open `frontend/index.html` in a browser, or serve the folder with any static server.

> Never commit real secrets. Only the public anon key belongs in client code, and never the `service_role` key.

## What I learned
- Designing a relational schema with foreign keys, cascades, and indexes for a chat app.
- Why access control should live in the database (RLS), not only in the frontend.
- Testing security rules with multiple users and unauthenticated requests.
- Trade-offs in features like username login, where convenience can leak information.
- Turning design ideas into working UI by writing clear specs for AI coding tools and reviewing the result.
