# Qimmah (قمة) – Stage 5: Project Closure

Stage 5 marks the formal closure of **Qimmah (قمة)**, a bilingual (Arabic / English) Saudi hiking trail discovery mobile platform built with a **Flutter** frontend, a **Python / Flask REST API** backend, and a **MySQL** database, deployed in production with automated testing and full project documentation.

This README summarizes the Stage 5 closure deliverables, project journey across stages, final technical state, testing results, team retrospective highlights, and repository links.

## Table of Contents

1. [Stage 5 Deliverables](#stage-5-deliverables)
2. [Project Summary and Final Status](#project-summary-and-final-status)
3. [Project Lifecycle Highlights](#project-lifecycle-highlights)
4. [Final Tech Stack and Production Environment](#final-tech-stack-and-production-environment)
5. [Key Features Delivered](#key-features-delivered)
6. [Testing and Quality Assurance](#testing-and-quality-assurance)
7. [Lessons Learned and Team Retrospective](#lessons-learned-and-team-retrospective)
8. [Repository and Project Links](#repository-and-project-links)

## Stage 5 Deliverables

| Deliverable | Description | Link / Location |
|---|---|---|
| Final Report | Results summary, comparison against initial goals, lessons learned, and team retrospective highlights | <!-- Add Final Report path or URL --> |
| Presentation Slide Deck | Full presentation covering team and project overview, process, architecture, demo, results, lessons learned, and conclusion | [Canva Presentation](https://canva.link/rcnkio02zx03u0l) |
| Live Presentation and MVP Demo | Recorded demo / walkthrough presenting core features and end-to-end flows | [YouTube Demo Video](https://youtu.be/noJSoeMeKjE?feature=shared) |
| Landing Page | Project showcase and landing page | [Qimmah Landing Page](https://portfolio-project-qimmah1.vercel.app/) |
| Stage 5 README | Consolidated closure documentation for Stage 5 | `README.md` |

## Project Summary and Final Status

**Qimmah (قمة)** enables visitors, registered hikers, and admins to explore hiking trails across Saudi Arabia, view trail details, starting/ending coordinates, and GeoJSON routes on interactive maps, filter trails by region and difficulty, search by trail name, manage saved and completed trails, write and read ratings and reviews, recover passwords via email OTP, and switch seamlessly between Arabic (`ar`) and English (`en`).

| Area | Final Status | Summary |
|---|---|---|
| Mobile Frontend (Flutter) | Completed | MVVM, feature-first architecture; guest, user, and admin flows; bilingual UI (`ar` / `en`) |
| Backend API (Flask & JWT) | Completed | REST API with role-based access, token blocklist logout, email OTP verification, and forgot/reset password flows |
| Database & Migrations (MySQL) | Completed | SQLAlchemy models, Flask-Migrate versions, bilingual (`_en`) trail attributes, GeoJSON routes, and seed scripts |
| External Integrations | Completed | Resend for OTP and password reset emails; Cloudinary for multipart trail image uploads |
| Production Hosting | Live | Backend on Railway, MySQL on Aiven, mobile app installed on team devices |
| Automated & Manual Testing | Completed | 137 passing `pytest` tests, Swagger production verification, and end-to-end app testing |

## Project Lifecycle Highlights

* **Stage 1 – Team Formation and Ideation:** Established collaboration workflows and tools, evaluated ideas against feasibility, technical alignment, impact, scalability, and market need, and defined initial product scope and team roles.
* **Stage 2 – Planning and Design:** Structured project planning, requirements, architecture/design foundations, and sprint tracking workflows.
* **Stage 3 – Technical Documentation and Core Setup:** Built core database schemas, API structure, authentication/role foundations, and technical documentation.
* **Stage 4 – Core Implementation and Integration:** Delivered the working Flutter mobile app, Flask API endpoints, MySQL persistence, Resend email OTP flows, Cloudinary image uploads, GeoJSON trail routes, bilingual trail fields, and comprehensive `pytest`, Swagger, and end-to-end testing.
* **Stage 5 – Project Closure:** Documented final results and lessons learned, conducted a team retrospective, prepared the presentation and MVP demo, and consolidated closure deliverables.

## Final Tech Stack and Production Environment

| Layer / Service | Details |
|---|---|
| Frontend | Flutter (MVVM, feature-first structure), map and location packages, `pinput`, bilingual (`ar` / `en`) support |
| Backend | Python, Flask, Flask-JWT-Extended / JWT, SQLAlchemy, Flask-Migrate |
| Database | MySQL (hosted on Aiven) |
| Backend Hosting | Railway — Base URL: `https://portfolio-project-production-d5d7.up.railway.app` |
| API Docs & Health | Swagger: `https://portfolio-project-production-d5d7.up.railway.app/apidocs/` · Health: `https://portfolio-project-production-d5d7.up.railway.app/api/health` |
| Email & Media | Resend (OTP and password reset emails), Cloudinary (trail image storage) |
| Dev & Collaboration | Git (`main` / `develop` / feature branches), GitHub (PRs, Issues, history), Docker, Trello |

All secrets and credentials are configured through environment variables and are never committed to version control.

## Key Features Delivered

* **Authentication and Account Security:** Email registration with OTP verification via Resend, resend code with cooldown/attempt limits, forgot/reset password flow (`POST /api/auth/forgot-password` and `POST /api/auth/reset-password`) with anti-enumeration behavior and password policy validation, login, logout with server-side token blocklist and local token removal, change password, and `isSuspended` enforcement on protected routes.
* **Trails Discovery and Bilingual Content:** Paginated trail listing (`GET /api/trails`) with `search`, `region`, `difficulty` (`easy`, `moderate`, `hard`), and `lang` (`ar` / `en`), full trail details (`GET /api/trails/{trail_id}`) with start/end points, GeoJSON routes, and safety tips, plus `_en` fields alongside Arabic fields in the `Trail` model.
* **Personal Progress and Community Reviews:** Per-user favorites (`GET`/`POST`/`DELETE /api/users/me/favorites`) and completed trails (`GET`/`POST`/`DELETE /api/users/me/completed-trails`) shown in **My Trails**, trail ratings and reviews (`GET`/`POST /api/trails/{trail_id}/reviews`, `PUT`/`DELETE /api/reviews/{review_id}`, `GET /api/users/me/reviews`) with automatic average rating calculation, and profile name updates (`GET`/`PUT /api/users/me`).
* **In-App Admin Moderation and Media:** Admin-only endpoints for creating, updating, and deleting trails, replacing GeoJSON routes (`PUT /api/admin/trails/{trail_id}/route`), uploading multipart images to Cloudinary (`POST /api/admin/trails/{trail_id}/images`), deleting any review, suspending/unsuspending users (preventing self-suspension), and viewing stats, users, and reviews.

## Testing and Quality Assurance

* **Automated Backend Tests (`pytest`):** **137 passed** across `backend/tests/` (`test_auth.py`, `test_auth_errors.py`, `test_logout.py`, `test_trails.py`, `test_favorites.py`, `test_completed_trails.py`, `test_reviews.py`, `test_users.py`, `test_admin.py`, and `test_health.py`), with external services (`Resend` and `Cloudinary`) mocked.
* **Production API Verification:** Endpoints verified manually on Railway via Swagger (`/apidocs/`) and `/api/health`.
* **End-to-End Validation:** Tested across Flutter mobile flows (guest browsing, sign-in prompt on restricted actions, OTP registration and login, password recovery, search and filters, favorites and completed trails, reviews, map and route display, profile editing, Arabic/English switching, admin operations with image upload, and logout).

## Lessons Learned and Team Retrospective

### What Went Well
* Clear separation of concerns in the backend (`routes`, `services`, `models`, `utils`) and feature-first MVVM organization in Flutter made adding features (such as password recovery and admin endpoints) and debugging structured and predictable.
* High automated test coverage (`137` passing `pytest` tests) and early integration testing against the deployed Railway/Aiven environment caught edge cases before final delivery.
* Supporting bilingual (`_en` / `ar`) fields and GeoJSON routes early kept API responses consistent across screens.

### Challenges and How They Were Handled
* **External Service Dependencies & Auth Edge Cases:** Handled OTP cooldowns, attempt limits, token revocation, account suspension checks, and non-enumerating password reset responses consistently, using mocks in automated tests.
* **Frontend / Backend & Localization Synchronization:** Coordinated API response fields, filter/language state updates, and production deployment steps closely between backend and frontend workstreams.
* **Scope and Timeline Management:** Prioritized core MVP capabilities and verification across sprints while tracking tasks and issues in GitHub and Trello.

### Recommendations for Future Projects
* Keep end-to-end localization/filter state checks and demo dry-runs in place earlier in each sprint.
* Allocate dedicated buffer time before final closure for polish, documentation updates, presentation rehearsal, and demo recording.
* Maintain consistent release/branching discipline across all deliverables (`README`, slides, report, and demo).

## Repository and Project Links

| Resource | Link |
|---|---|
| Landing Page | [Qimmah Landing Page](https://portfolio-project-qimmah1.vercel.app/) |
| Presentation Slides | [Canva Presentation](https://canva.link/rcnkio02zx03u0l) |
| YouTube Demo Video | [YouTube Demo Video](https://youtu.be/noJSoeMeKjE?feature=shared) |
| GitHub Repository | [Portfolio-Project](https://github.com/RahafN1/Portfolio-Project) |
| Pull Requests | [Pull Requests](https://github.com/RahafN1/Portfolio-Project/pulls) |
| Issues | [GitHub Issues](https://github.com/RahafN1/Portfolio-Project/issues) |
| Develop History | [Develop Commits](https://github.com/RahafN1/Portfolio-Project/commits/develop) |
| Trello Board | [Trello Board](https://trello.com/b/r5Y44lqR) |
| Stage 4 Test Plan | [STAGE4_TEST_PLAN.md](https://github.com/RahafN1/Portfolio-Project/blob/develop/Stage4/Qimmah_app/docs/STAGE4_TEST_PLAN.md) |
| Sprint Docs | [Sprint 1](Qimmah_app/docs/project-management/sprint-01/) · [Sprint 2](Qimmah_app/docs/project-management/sprint-02/) · [Sprint 3](Qimmah_app/docs/project-management/sprint-03/) |
