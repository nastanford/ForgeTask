# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

ForgeTask is the example to-do (CRUD) app for the ForgeCF framework. It runs on Adobe ColdFusion and Lucee (local dev: CommandBox, Lucee 7, port 8080).

# Commands
- Setup: `box install` (installs TestBox into `testbox/`), `cp .env.example .env`, `box server start`.
- App: http://localhost:8080/ — all routes live under `/index.cfm/...` (e.g. `/index.cfm/tasks/3`).
- Tests (server must be running): `curl "http://localhost:8080/tests/runner.cfm?reporter=text"`. Specs are TestBox BDD in `tests/specs/`; to run one spec, use TestBox's `testBundles` URL param (e.g. `&testBundles=tests.specs.TaskSpec`) or run `box testbox run`.
- Reload after changing `config/` or services: `?reload=true` (only honored when `FORGE_DEBUG=true` in `.env`); otherwise restart the server. Tasks are in memory, so a restart resets them to seed data.
- Startup/fatal errors show only a bare "Something went wrong" page; the detail is in the `forgecf` log under the CommandBox server's `logs/` directory.

# Architecture
- **Bootstrap:** `Application.cfc` builds `forgecf.Framework` once into `application.forge`, passing `config/App.cfc` (settings from env vars), `config/Services.cfc` (DI registrations), and `config/Routes.cfc` (explicit routes). `index.cfm` calls `application.forge.handle()`.
- **Request flow:** `Router.match` (404/405 before middleware) → `Pipeline` (`FlashMiddleware`, `CsrfMiddleware`) → `Dispatcher` → `Controller.action(req)` → returns an `HttpResponse` (`view()`, `redirect()`, `json()`). Errors are turned into pages by `forgecf/errors/ErrorHandler.cfc`; throw via `notFound()` / `forbidden()`.
- **Controllers** extend `forgecf.Controller`; dependencies are injected by declaring `property name="tasks" inject="true";` matching a name registered in `config/Services.cfc`. Helpers must be `private` (public methods are routable actions). Don't name an action `view` — it shadows the render helper (hence `show`).
- **Models:** `models/Task.cfc` holds business rules/validation; `models/InMemoryTaskRepository.cfc` is storage (`findAll`, `findById`, `insert`, `update`, `delete`). To add a DB, write a repository with the same methods using parameterized `queryExecute()` and swap the `taskRepository` registration — nothing else changes.
- **Views** (`.cfm`, tags allowed here) render inside `views/layouts/default.cfm`; HTMX requests get the view without layout. Helpers available in views: `e()` (HTML encode), `attr()`, `assetUrl()`, `csrfField()`, `csrfToken()`, and `ui` (ForgeUI components from `forgeui/`). Files prefixed `_` are partials.
- **Forms:** every form includes `#csrfField()#`; PUT/PATCH/DELETE are sent as POST with a hidden `_method` field. Use post/redirect/get with flash `notice` messages.
- `forgecf/` is the framework — don't edit it; suggest framework changes to the user instead.

# Gotchas
- Unscoped calls to component methods named like built-in functions (`insert`, `find`, etc.) hit the BIF; call them with `this.` / `variables.`.
- Lucee `scriptProtect` rewrites `<script` in input to `<invalidTag`.
- Read env vars via `java.lang.System.getenv` (as in `config/App.cfc`); `server.system.environment` is Lucee-only.

# Development Standards
- **ColdFusion:** Pure CFScript only; no CFML tags in CFC business logic. Maintain Adobe ColdFusion and Lucee compatibility.
- **Formatting:** 2-space indentation; opening braces on a new line. Use ternaries when they improve readability.
- **Architecture:** Follow MVC. Controllers coordinate, Services handle business logic, DAOs handle database access. Keep SQL out of controllers and views.
- **Database:** Use snake_case for tables/columns. Primary keys: `id`. Audit fields: `created_at`, `updated_at`, `created_by`, `updated_by`. Always use parameterized queries.
- **Security:** Validate input, encode output, prevent SQL injection, XSS, and CSRF. Never expose secrets. Enforce server-side authorization.
- **Code Quality:** Prioritize readable, maintainable code. Avoid duplication, unnecessary complexity, and unrelated changes. Follow existing project conventions.
- **Testing:** Run relevant tests after changes. Never claim tests passed unless actually executed.
- **Response Style:** Provide minimal, targeted code diffs without conversational fluff. Explain important tradeoffs when necessary.
