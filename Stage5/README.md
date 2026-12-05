# Stage 5: Final Report — Qimmah (قمة)

## Table of Contents

- [Team Members](#team-members)
- [Portfolio Landing Page Deliverables](#portfolio-landing-page-deliverables)
- [Results Summary](#results-summary)
  - [Project Overview](#project-overview)
  - [Project Journey Overview](#project-journey-overview)
  - [MVP Feature Completion](#mvp-feature-completion)
  - [SMART Objectives Evaluation](#smart-objectives-evaluation)
  - [Key Project Outcomes](#key-project-outcomes)
  - [Technical Stack Delivered](#technical-stack-delivered)
- [Lessons Learned](#lessons-learned)
  - [What Went Well](#what-went-well)
  - [Challenges and How They Were Addressed](#challenges-and-how-they-were-addressed)
  - [Recommendations for Future Projects](#recommendations-for-future-projects)
- [Team Retrospective](#team-retrospective)
  - [What Worked Well as a Team](#what-worked-well-as-a-team)
  - [What We Would Do Differently](#what-we-would-do-differently)
  - [Individual Contributions](#individual-contributions)
  - [Overall Team Assessment](#overall-team-assessment)

---

## Team Members

| Team Member | Role |
|---|---|
| Rahaf Alabdalh | Project Manager / Backend & Frontend Contributor |
| Sarah Alkhubaizy | Backend & Testing Contributor |
| Dhay Aldhwayan | Frontend Developer |
| Zahraa Ali Alhussain | Backend & Testing Developer |

---

## Portfolio Landing Page Deliverables

1. **Landing Page URL**  
   [Visit the live Qimmah landing page](https://portfolio-project-qimmah1.vercel.app/)
2. **YouTube Demo Video**  
   [Watch the Qimmah demo on YouTube](https://youtu.be/noJSoeMeKjE?feature=shared)
3. **Project Presentation**  
   [View the Qimmah project presentation on Canva](https://canva.link/rcnkio02zx03u0l)
4. **Project Repository**  
   [Qimmah Portfolio Project on GitHub](https://github.com/RahafN1/Portfolio-Project)
5. **Team GitHub Profiles**

| Team Member | GitHub Profile |
|---|---|
| Rahaf Alabdalh | [RahafN1](https://github.com/RahafN1) |
| Sarah Alkhubaizy | <!-- Add Sarah's GitHub username/link --> |
| Dhay Aldhwayan | <!-- Add Dhay's GitHub username/link --> |
| Zahraa Ali Alhussain | [alzahra3ali-bit](https://github.com/alzahra3ali-bit) |

The landing-page About section contains the project story and team details.

---

## Results Summary

### Project Overview

**Qimmah (قمة)** is a bilingual (Arabic / English) mobile platform designed to support the outdoor and hiking community in Saudi Arabia by helping users discover hiking trails, inspect routes on interactive maps, and track their hiking progress.

The platform enables users to:
- Browse trails as a guest or register and log in with email OTP verification.
- Recover forgotten passwords securely via email OTP (`forgot-password` / `reset-password`).
- Search trails by name and filter by region and difficulty (`easy`, `moderate`, `hard`).
- Switch seamlessly between Arabic (`ar`) and English (`en`) across the UI and trail content.
- View full trail details, starting and ending coordinates, safety tips, and GeoJSON routes on interactive maps.
- Save trails to **Favorites** and mark trails as **Completed** inside **My Trails**.
- Add, edit, and delete reviews and ratings with automatic average rating calculation.
- Manage profile details (`GET` / `PUT /api/users/me`) and change passwords.
- Allow admins to create, edit, and delete trails, upload trail images via Cloudinary, replace GeoJSON routes, moderate reviews, suspend/unsuspend users, and monitor platform statistics directly inside the mobile app.

The MVP focuses on providing a reliable, localized, and structured trail discovery experience for hikers across Saudi Arabia while giving administrators full content and moderation control.

---

### Project Journey Overview

The Qimmah project progressed through five structured stages, starting from initial ideation and ending with a deployed full-stack MVP and final project reflection.

* **Stage 1: Ideation**  
  The team identified a need for a centralized, bilingual information hub for hiking trails across Saudi Arabia. The idea focused on helping hikers discover verified trails, difficulty levels, safety tips, and exact route coordinates in one mobile app.
* **Stage 2: Planning**  
  During the planning stage, the team defined the project scope, user personas (guest, registered hiker, admin), MVP objectives, risks, and feature priorities. The team also prepared the Project Charter and organized task tracking on Trello.
* **Stage 3: Technical Documentation**  
  The team documented the technical foundation of the project, including system architecture, database schema, REST API specifications, authentication flows, and MVVM mobile structure.
* **Stage 4: Development and Testing**  
  The MVP was implemented using **Flutter** (MVVM, feature-first structure), **Python / Flask**, **MySQL**, **SQLAlchemy**, **JWT**, **Resend**, and **Cloudinary**, hosted on **Railway** and **Aiven**. Core features were developed and verified through **137 automated `pytest` tests**, Swagger production checks, and end-to-end mobile testing.
* **Stage 5: Closure and Reflection**  
  The final stage focuses on documenting the final results, reflecting on team performance, preparing the Canva presentation, launching the Vercel landing page, and demonstrating the MVP on YouTube.

---

### MVP Feature Completion

| Feature | Planned | Delivered | Status |
|---|---|---|---|
| User Registration with Email OTP | Yes | Yes | Complete |
| Login, Logout (Token Blocklist), and Role-Based Access | Yes | Yes | Complete |
| Forgot & Reset Password (Email OTP) | Yes | Yes | Complete |
| Change Password & Profile Management | Yes | Yes | Complete |
| Trails Catalog (List, Search, Region & Difficulty Filters) | Yes | Yes | Complete |
| Bilingual Support (Arabic / English UI & Trail Data) | Yes | Yes | Complete |
| Trail Detail Pages & GeoJSON Map Routes | Yes | Yes | Complete |
| Favorites (Save / Remove Trails) | Yes | Yes | Complete |
| Completed Trails Tracking | Yes | Yes | Complete |
| Reviews & Ratings (Create, Edit, Delete, Average Rating) | Yes | Yes | Complete |
| In-App Admin Dashboard & Stats | Yes | Yes | Complete |
| Admin Trail CRUD & GeoJSON Route Updates | Yes | Yes | Complete |
| Trail Image Upload (Cloudinary) | Yes | Yes | Complete |
| Admin Moderation (Delete Reviews, Suspend/Unsuspend Users) | Yes | Yes | Complete |
| Seed Data & Database Migrations | Yes | Yes | Complete |
| Automated Backend Tests (`pytest`) | Yes | Yes | Complete |
| Testing & Production Environment Documentation | Yes | Yes | Complete |

---

### SMART Objectives Evaluation

| Objective | Target | Result |
|---|---|---|
| User Access & Security | Users can register with OTP, log in, recover passwords, and access role-specific features | Email OTP registration, forgot/reset password, JWT blocklist logout, and role guards were implemented and tested |
| Trails Discovery | Visitors and users can browse trails and inspect routes on maps | Trails API, GeoJSON routes, and interactive Flutter map views were connected to production data |
| Search, Filtering & Localization | Users can search, filter by region/difficulty, and switch languages (`ar`/`en`) | Debounced search, query filters, and bilingual (`_en` / Arabic) endpoints were implemented |
| Personal Progress | Authenticated users can manage favorites and completed trails | Per-user favorites and completed trails endpoints and **My Trails** screens were delivered |
| Community Reviews | Users can rate and review trails | Full review CRUD with rating validation (`1–5`) and average rating calculation was implemented |
| Admin Control & Media | Admins can manage trails, upload images, and moderate users/reviews | Protected `/api/admin/*` endpoints and in-app admin screens with Cloudinary uploads were delivered |
| Production Deployment | Backend and database must run reliably in production | API deployed on Railway and MySQL database hosted on Aiven with health check and Swagger docs |
| Testing & Quality | Core workflows must be verified before delivery | **137 automated `pytest` tests** (with mocked external services), Swagger checks, and end-to-end tests passed |

---

### Key Project Outcomes

- The team delivered a working full-stack mobile MVP deployed in production.
- The application supports three distinct access levels: **guest**, **authenticated user**, and **admin**.
- The Flutter mobile app is connected to the live Flask REST API on Railway and MySQL database on Aiven.
- The backend enforces input validation, JWT authentication, token blocklist revocation on logout, account suspension checks, and unified error responses.
- Trails support full Arabic and English localization (`ar` / `en`) along with GeoJSON route coordinates.
- Authenticated users can save favorites, mark trails as completed, and post/edit/delete reviews.
- Admins can add/update/delete trails, upload multiple trail images to Cloudinary, update trail GeoJSON routes, moderate reviews, and suspend/unsuspend users directly from the mobile app.
- Seed scripts (`trails.sql`, GeoJSON route files, and English translation scripts) and Flask-Migrate versions enable repeatable database setup.
- **137 automated `pytest` tests** verify authentication, OTP errors, password recovery, trails, favorites, completed trails, reviews, profile updates, admin routes, and health checks.

---

### Technical Stack Delivered

| Layer | Technology | Purpose |
|---|---|---|
| Frontend | Flutter (Dart) | Build a cross-platform mobile application using MVVM and feature-first architecture |
| Maps & Location | `flutter_map`, `geolocator` | Render trail markers, GeoJSON hiking routes, and device location |
| UI Components | `pinput`, Flutter Localization (`l10n`) | OTP verification inputs and seamless Arabic/English language switching |
| Backend | Python, Flask | Build structured RESTful API endpoints |
| Authentication | JWT (`Flask-JWT-Extended`), Server Token Blocklist | Secure login, role-based access control, and immediate token revocation on logout |
| Database | MySQL (hosted on Aiven) | Store users, trails, GeoJSON routes, favorites, completed trails, and reviews |
| ORM & Migrations | SQLAlchemy, Flask-Migrate | Manage database models, relationships, and schema migrations |
| Email Service | Resend | Send account verification and password reset OTP emails |
| Image Upload | Cloudinary | Upload and host trail images via multipart requests |
| API Documentation | Swagger (`/apidocs/`) | Document and manually verify production API endpoints |
| Automated Testing | `pytest` (with mocked Resend & Cloudinary) | Run 137 automated unit and integration tests across all backend modules |
| Containerization | Docker | Package the Flask backend for consistent deployment |
| Deployment | Railway & Aiven | Host the production Flask API (Railway) and managed MySQL database (Aiven) |
| Project Management | GitHub & Trello | Version control, pull request reviews, issue tracking, and sprint task boards |

---

## Lessons Learned

### What Went Well

* **Clear Feature and Layer Separation**  
  Organizing the backend into `routes`, `services`, `models`, and `utils` and structuring the Flutter app with MVVM (`data`, `models`, `viewmodels`, `views`) made adding features like password recovery and admin moderation clean and predictable.
* **Strong Authentication and Role-Based Access Control**  
  Implementing email OTP verification, token blocklist logout, `isSuspended` checks, and strict role decorators protected sensitive admin operations while keeping guest browsing friction-free.
* **Bilingual and Geospatial Data Readiness**  
  Designing the `Trail` model early with paired Arabic and `_en` fields alongside GeoJSON routes ensured smooth localization switching and accurate map rendering.
* **Frontend and Backend Production Integration**  
  Connecting the Flutter mobile app directly to the deployed Railway API and Aiven database allowed thorough end-to-end testing with real data and Cloudinary images.
* **Comprehensive Automated Testing**  
  Writing **137 `pytest` tests** covering both happy paths and validation/authorization edge cases gave the team high confidence when refactoring or adding new endpoints.

---

### Challenges and How They Were Addressed

* **Challenge 1: Managing Role-Based Access and Account States**  
  The app needed to handle guests, unverified users, suspended users, normal users, and admins without exposing restricted routes.  
  * **Solution:** Added centralized decorators (`@login_required`, `@admin_required`), server-side JWT blocklisting on logout, `isSuspended` checks on every protected request, and guest sign-in prompts on the frontend.  
  * **Lesson Learned:** Authorization rules and account states should be enforced consistently at both the API middleware layer and the UI layer.

* **Challenge 2: Authentication Edge Cases (OTP & Password Recovery)**  
  Email OTP flows and password reset endpoints required protection against brute-force attempts, spam resends, and email enumeration.  
  * **Solution:** Enforced OTP expiration, maximum verification attempt limits, resend cooldown timers, and generic responses on `forgot-password` while clearing OTP fields upon successful password reset.  
  * **Lesson Learned:** Security-sensitive flows require explicit edge-case testing for expired codes, cooldowns, and invalid tokens.

* **Challenge 3: Bilingual Localization and Filter Synchronization**  
  Switching between Arabic and English while applying search, region, and difficulty filters needed consistent state updates between Flutter and the Flask API.  
  * **Solution:** Standardized the `lang` (`ar` / `en`) query parameter across trail endpoints, debounced search inputs on the frontend, and verified filter combinations end-to-end.  
  * **Lesson Learned:** Localization and query filter states should be tested together across every screen reload and language toggle.

* **Challenge 4: Third-Party Service Configuration (Resend & Cloudinary)**  
  Email delivery and multipart image uploads depended on external credentials that could disrupt local testing or CI runs.  
  * **Solution:** Isolated Resend and Cloudinary logic inside dedicated service modules (`email_service.py`, `cloudinary_service.py`), managed secrets via environment variables, and mocked both services in `pytest`.  
  * **Lesson Learned:** Wrapping external integrations in service layers keeps business logic clean and makes automated testing fast and reliable.

* **Challenge 5: Team Coordination Across Mobile and Backend**  
  Team members worked concurrently on Flutter screens, Flask routes, database setup, and testing.  
  * **Solution:** Used feature branches, Pull Request reviews on GitHub, Swagger API docs as a shared contract, and Trello boards to track tasks.  
  * **Lesson Learned:** Keeping API contracts (Swagger) and task boards updated prevents integration mismatches.

---

### Recommendations for Future Projects

- Define API contracts, role permissions, and localization fields early in the planning stage.
- Maintain shared error formats (`{"error": "..."}`) and validation rules across all endpoints from day one.
- Write automated tests alongside every new endpoint rather than batching them at the end.
- Prepare seed data and GeoJSON fixtures early to accelerate UI and map development.
- Reserve dedicated buffer time before final closure for end-to-end polish, landing page updates, and demo recording.
- Document all environment variables clearly for seamless onboarding and deployment.

---

## Team Retrospective

The team conducted a retrospective to reflect on the project experience, evaluate collaboration, and identify improvements for future projects.

### What Worked Well as a Team

- The team successfully delivered a complete, deployed mobile MVP across all five stages.
- Clear division of work across database design, backend models/APIs, Flutter frontend screens, and testing kept progress structured.
- GitHub Pull Requests and peer code reviews maintained code quality and prevented regressions on `main` and `develop`.
- Trello boards kept tasks, priorities, and blockers visible across the team.
- **137 automated `pytest` tests** and Swagger production verification ensured high reliability before the final demo.

### What We Would Do Differently

- Start end-to-end integration testing between Flutter and the deployed backend earlier in each stage.
- Lock down localization keys and filter edge cases earlier to reduce late UI adjustments.
- Allocate more buffer time prior to Stage 5 closure for rehearsing the live presentation and polishing deliverables.
- Keep README and test documentation updated incrementally after each merged PR.

---

### Individual Contributions

| Member | Primary Contributions |
|---|---|
| Rahaf Alabdalh | Project management, and Flutter frontend development |
| Sarah Alkhubaizy | Backend testing and quality verification, # Stage 5: Final Report — Qimmah (قمة)

## Table of Contents

- [Team Members](#team-members)
- [Portfolio Landing Page Deliverables](#portfolio-landing-page-deliverables)
- [Results Summary](#results-summary)
  - [Project Overview](#project-overview)
  - [Project Journey Overview](#project-journey-overview)
  - [MVP Feature Completion](#mvp-feature-completion)
  - [SMART Objectives Evaluation](#smart-objectives-evaluation)
  - [Key Project Outcomes](#key-project-outcomes)
  - [Technical Stack Delivered](#technical-stack-delivered)
- [Lessons Learned](#lessons-learned)
  - [What Went Well](#what-went-well)
  - [Challenges and How They Were Addressed](#challenges-and-how-they-were-addressed)
  - [Recommendations for Future Projects](#recommendations-for-future-projects)
- [Team Retrospective](#team-retrospective)
  - [What Worked Well as a Team](#what-worked-well-as-a-team)
  - [What We Would Do Differently](#what-we-would-do-differently)
  - [Individual Contributions](#individual-contributions)
  - [Overall Team Assessment](#overall-team-assessment)

---

## Team Members

| Team Member | Role |
|---|---|
| Rahaf Alabdalh | Project Manager / Backend & Frontend Contributor |
| Sarah Alkhubaizy | Backend & Testing Contributor |
| Dhay Aldhwayan | Frontend Developer |
| Zahraa Ali Alhussain | Backend & Testing Developer |

---

## Portfolio Landing Page Deliverables

1. **Landing Page URL**  
   [Visit the live Qimmah landing page](https://portfolio-project-qimmah1.vercel.app/)
2. **YouTube Demo Video**  
   [Watch the Qimmah demo on YouTube](https://youtu.be/noJSoeMeKjE?feature=shared)
3. **Project Presentation**  
   [View the Qimmah project presentation on Canva](https://canva.link/rcnkio02zx03u0l)
4. **Project Repository**  
   [Qimmah Portfolio Project on GitHub](https://github.com/RahafN1/Portfolio-Project)
5. **Team GitHub Profiles**

| Team Member | GitHub Profile |
|---|---|
| Rahaf Alabdalh | [RahafN1](https://github.com/RahafN1) |
| Sarah Alkhubaizy | <!-- Add Sarah's GitHub username/link --> |
| Dhay Aldhwayan | <!-- Add Dhay's GitHub username/link --> |
| Zahraa Ali Alhussain | [alzahra3ali-bit](https://github.com/alzahra3ali-bit) |

The landing-page About section contains the project story and team details.

---

## Results Summary

### Project Overview

**Qimmah (قمة)** is a bilingual (Arabic / English) mobile platform designed to support the outdoor and hiking community in Saudi Arabia by helping users discover hiking trails, inspect routes on interactive maps, and track their hiking progress.

The platform enables users to:
- Browse trails as a guest or register and log in with email OTP verification.
- Recover forgotten passwords securely via email OTP (`forgot-password` / `reset-password`).
- Search trails by name and filter by region and difficulty (`easy`, `moderate`, `hard`).
- Switch seamlessly between Arabic (`ar`) and English (`en`) across the UI and trail content.
- View full trail details, starting and ending coordinates, safety tips, and GeoJSON routes on interactive maps.
- Save trails to **Favorites** and mark trails as **Completed** inside **My Trails**.
- Add, edit, and delete reviews and ratings with automatic average rating calculation.
- Manage profile details (`GET` / `PUT /api/users/me`) and change passwords.
- Allow admins to create, edit, and delete trails, upload trail images via Cloudinary, replace GeoJSON routes, moderate reviews, suspend/unsuspend users, and monitor platform statistics directly inside the mobile app.

The MVP focuses on providing a reliable, localized, and structured trail discovery experience for hikers across Saudi Arabia while giving administrators full content and moderation control.

---

### Project Journey Overview

The Qimmah project progressed through five structured stages, starting from initial ideation and ending with a deployed full-stack MVP and final project reflection.

* **Stage 1: Ideation**  
  The team identified a need for a centralized, bilingual information hub for hiking trails across Saudi Arabia. The idea focused on helping hikers discover verified trails, difficulty levels, safety tips, and exact route coordinates in one mobile app.
* **Stage 2: Planning**  
  During the planning stage, the team defined the project scope, user personas (guest, registered hiker, admin), MVP objectives, risks, and feature priorities. The team also prepared the Project Charter and organized task tracking on Trello.
* **Stage 3: Technical Documentation**  
  The team documented the technical foundation of the project, including system architecture, database schema, REST API specifications, authentication flows, and MVVM mobile structure.
* **Stage 4: Development and Testing**  
  The MVP was implemented using **Flutter** (MVVM, feature-first structure), **Python / Flask**, **MySQL**, **SQLAlchemy**, **JWT**, **Resend**, and **Cloudinary**, hosted on **Railway** and **Aiven**. Core features were developed and verified through **137 automated `pytest` tests**, Swagger production checks, and end-to-end mobile testing.
* **Stage 5: Closure and Reflection**  
  The final stage focuses on documenting the final results, reflecting on team performance, preparing the Canva presentation, launching the Vercel landing page, and demonstrating the MVP on YouTube.

---

### MVP Feature Completion

| Feature | Planned | Delivered | Status |
|---|---|---|---|
| User Registration with Email OTP | Yes | Yes | Complete |
| Login, Logout (Token Blocklist), and Role-Based Access | Yes | Yes | Complete |
| Forgot & Reset Password (Email OTP) | Yes | Yes | Complete |
| Change Password & Profile Management | Yes | Yes | Complete |
| Trails Catalog (List, Search, Region & Difficulty Filters) | Yes | Yes | Complete |
| Bilingual Support (Arabic / English UI & Trail Data) | Yes | Yes | Complete |
| Trail Detail Pages & GeoJSON Map Routes | Yes | Yes | Complete |
| Favorites (Save / Remove Trails) | Yes | Yes | Complete |
| Completed Trails Tracking | Yes | Yes | Complete |
| Reviews & Ratings (Create, Edit, Delete, Average Rating) | Yes | Yes | Complete |
| In-App Admin Dashboard & Stats | Yes | Yes | Complete |
| Admin Trail CRUD & GeoJSON Route Updates | Yes | Yes | Complete |
| Trail Image Upload (Cloudinary) | Yes | Yes | Complete |
| Admin Moderation (Delete Reviews, Suspend/Unsuspend Users) | Yes | Yes | Complete |
| Seed Data & Database Migrations | Yes | Yes | Complete |
| Automated Backend Tests (`pytest`) | Yes | Yes | Complete |
| Testing & Production Environment Documentation | Yes | Yes | Complete |

---

### SMART Objectives Evaluation

| Objective | Target | Result |
|---|---|---|
| User Access & Security | Users can register with OTP, log in, recover passwords, and access role-specific features | Email OTP registration, forgot/reset password, JWT blocklist logout, and role guards were implemented and tested |
| Trails Discovery | Visitors and users can browse trails and inspect routes on maps | Trails API, GeoJSON routes, and interactive Flutter map views were connected to production data |
| Search, Filtering & Localization | Users can search, filter by region/difficulty, and switch languages (`ar`/`en`) | Debounced search, query filters, and bilingual (`_en` / Arabic) endpoints were implemented |
| Personal Progress | Authenticated users can manage favorites and completed trails | Per-user favorites and completed trails endpoints and **My Trails** screens were delivered |
| Community Reviews | Users can rate and review trails | Full review CRUD with rating validation (`1–5`) and average rating calculation was implemented |
| Admin Control & Media | Admins can manage trails, upload images, and moderate users/reviews | Protected `/api/admin/*` endpoints and in-app admin screens with Cloudinary uploads were delivered |
| Production Deployment | Backend and database must run reliably in production | API deployed on Railway and MySQL database hosted on Aiven with health check and Swagger docs |
| Testing & Quality | Core workflows must be verified before delivery | **137 automated `pytest` tests** (with mocked external services), Swagger checks, and end-to-end tests passed |

---

### Key Project Outcomes

- The team delivered a working full-stack mobile MVP deployed in production.
- The application supports three distinct access levels: **guest**, **authenticated user**, and **admin**.
- The Flutter mobile app is connected to the live Flask REST API on Railway and MySQL database on Aiven.
- The backend enforces input validation, JWT authentication, token blocklist revocation on logout, account suspension checks, and unified error responses.
- Trails support full Arabic and English localization (`ar` / `en`) along with GeoJSON route coordinates.
- Authenticated users can save favorites, mark trails as completed, and post/edit/delete reviews.
- Admins can add/update/delete trails, upload multiple trail images to Cloudinary, update trail GeoJSON routes, moderate reviews, and suspend/unsuspend users directly from the mobile app.
- Seed scripts (`trails.sql`, GeoJSON route files, and English translation scripts) and Flask-Migrate versions enable repeatable database setup.
- **137 automated `pytest` tests** verify authentication, OTP errors, password recovery, trails, favorites, completed trails, reviews, profile updates, admin routes, and health checks.

---

### Technical Stack Delivered

| Layer | Technology | Purpose |
|---|---|---|
| Frontend | Flutter (Dart) | Build a cross-platform mobile application using MVVM and feature-first architecture |
| Maps & Location | `flutter_map`, `geolocator` | Render trail markers, GeoJSON hiking routes, and device location |
| UI Components | `pinput`, Flutter Localization (`l10n`) | OTP verification inputs and seamless Arabic/English language switching |
| Backend | Python, Flask | Build structured RESTful API endpoints |
| Authentication | JWT (`Flask-JWT-Extended`), Server Token Blocklist | Secure login, role-based access control, and immediate token revocation on logout |
| Database | MySQL (hosted on Aiven) | Store users, trails, GeoJSON routes, favorites, completed trails, and reviews |
| ORM & Migrations | SQLAlchemy, Flask-Migrate | Manage database models, relationships, and schema migrations |
| Email Service | Resend | Send account verification and password reset OTP emails |
| Image Upload | Cloudinary | Upload and host trail images via multipart requests |
| API Documentation | Swagger (`/apidocs/`) | Document and manually verify production API endpoints |
| Automated Testing | `pytest` (with mocked Resend & Cloudinary) | Run 137 automated unit and integration tests across all backend modules |
| Containerization | Docker | Package the Flask backend for consistent deployment |
| Deployment | Railway & Aiven | Host the production Flask API (Railway) and managed MySQL database (Aiven) |
| Project Management | GitHub & Trello | Version control, pull request reviews, issue tracking, and sprint task boards |

---

## Lessons Learned

### What Went Well

* **Clear Feature and Layer Separation**  
  Organizing the backend into `routes`, `services`, `models`, and `utils` and structuring the Flutter app with MVVM (`data`, `models`, `viewmodels`, `views`) made adding features like password recovery and admin moderation clean and predictable.
* **Strong Authentication and Role-Based Access Control**  
  Implementing email OTP verification, token blocklist logout, `isSuspended` checks, and strict role decorators protected sensitive admin operations while keeping guest browsing friction-free.
* **Bilingual and Geospatial Data Readiness**  
  Designing the `Trail` model early with paired Arabic and `_en` fields alongside GeoJSON routes ensured smooth localization switching and accurate map rendering.
* **Frontend and Backend Production Integration**  
  Connecting the Flutter mobile app directly to the deployed Railway API and Aiven database allowed thorough end-to-end testing with real data and Cloudinary images.
* **Comprehensive Automated Testing**  
  Writing **137 `pytest` tests** covering both happy paths and validation/authorization edge cases gave the team high confidence when refactoring or adding new endpoints.

---

### Challenges and How They Were Addressed

* **Challenge 1: Managing Role-Based Access and Account States**  
  The app needed to handle guests, unverified users, suspended users, normal users, and admins without exposing restricted routes.  
  * **Solution:** Added centralized decorators (`@login_required`, `@admin_required`), server-side JWT blocklisting on logout, `isSuspended` checks on every protected request, and guest sign-in prompts on the frontend.  
  * **Lesson Learned:** Authorization rules and account states should be enforced consistently at both the API middleware layer and the UI layer.

* **Challenge 2: Authentication Edge Cases (OTP & Password Recovery)**  
  Email OTP flows and password reset endpoints required protection against brute-force attempts, spam resends, and email enumeration.  
  * **Solution:** Enforced OTP expiration, maximum verification attempt limits, resend cooldown timers, and generic responses on `forgot-password` while clearing OTP fields upon successful password reset.  
  * **Lesson Learned:** Security-sensitive flows require explicit edge-case testing for expired codes, cooldowns, and invalid tokens.

* **Challenge 3: Bilingual Localization and Filter Synchronization**  
  Switching between Arabic and English while applying search, region, and difficulty filters needed consistent state updates between Flutter and the Flask API.  
  * **Solution:** Standardized the `lang` (`ar` / `en`) query parameter across trail endpoints, debounced search inputs on the frontend, and verified filter combinations end-to-end.  
  * **Lesson Learned:** Localization and query filter states should be tested together across every screen reload and language toggle.

* **Challenge 4: Third-Party Service Configuration (Resend & Cloudinary)**  
  Email delivery and multipart image uploads depended on external credentials that could disrupt local testing or CI runs.  
  * **Solution:** Isolated Resend and Cloudinary logic inside dedicated service modules (`email_service.py`, `cloudinary_service.py`), managed secrets via environment variables, and mocked both services in `pytest`.  
  * **Lesson Learned:** Wrapping external integrations in service layers keeps business logic clean and makes automated testing fast and reliable.

* **Challenge 5: Team Coordination Across Mobile and Backend**  
  Team members worked concurrently on Flutter screens, Flask routes, database setup, and testing.  
  * **Solution:** Used feature branches, Pull Request reviews on GitHub, Swagger API docs as a shared contract, and Trello boards to track tasks.  
  * **Lesson Learned:** Keeping API contracts (Swagger) and task boards updated prevents integration mismatches.

---

### Recommendations for Future Projects

- Define API contracts, role permissions, and localization fields early in the planning stage.
- Maintain shared error formats (`{"error": "..."}`) and validation rules across all endpoints from day one.
- Write automated tests alongside every new endpoint rather than batching them at the end.
- Prepare seed data and GeoJSON fixtures early to accelerate UI and map development.
- Reserve dedicated buffer time before final closure for end-to-end polish, landing page updates, and demo recording.
- Document all environment variables clearly for seamless onboarding and deployment.

---

## Team Retrospective

The team conducted a retrospective to reflect on the project experience, evaluate collaboration, and identify improvements for future projects.

### What Worked Well as a Team

- The team successfully delivered a complete, deployed mobile MVP across all five stages.
- Clear division of work across database design, backend models/APIs, Flutter frontend screens, and testing kept progress structured.
- GitHub Pull Requests and peer code reviews maintained code quality and prevented regressions on `main` and `develop`.
- Trello boards kept tasks, priorities, and blockers visible across the team.
- **137 automated `pytest` tests** and Swagger production verification ensured high reliability before the final demo.

### What We Would Do Differently

- Start end-to-end integration testing between Flutter and the deployed backend earlier in each stage.
- Lock down localization keys and filter edge cases earlier to reduce late UI adjustments.
- Allocate more buffer time prior to Stage 5 closure for rehearsing the live presentation and polishing deliverables.
- Keep README and test documentation updated incrementally after each merged PR.

---

### Individual Contributions

| Member | Primary Contributions |
|---|---|
| Rahaf Alabdalh | Project management, and Flutter frontend development |
| Sarah Alkhubaizy | Backend testing and quality verification, database setup |
| Dhay Aldhwayan | Flutter frontend development |
| Zahraa Ali Alhussain | Backend models, REST API implementation, and automated testing (`pytest`) |

---

### Overall Team Assessment

The team successfully delivered a functional, bilingual full-stack mobile MVP (**Qimmah / قمة**) within the planned five-stage timeline.

The project provided practical hands-on experience in:
- Full-stack mobile and REST API development (Flutter + Flask).
- Relational and geospatial data modeling (MySQL + GeoJSON).
- Secure authentication, OTP verification, password recovery, and role-based authorization.
- Third-party cloud integrations (Resend, Cloudinary, Railway, Aiven).
- Automated testing (`pytest`), API verification (Swagger), and collaborative Git workflows.

Despite challenges related to role permissions, OTP security edge cases, bilingual filter synchronization, and cloud deployment, the team resolved all issues effectively through structured debugging, code reviews, and close collaboration. |
| Dhay Aldhwayan | Flutter frontend development |
| Zahraa Alhussain | Backend models, REST API implementation, and automated testing (`pytest`) |

---

### Overall Team Assessment

The team successfully delivered a functional, bilingual full-stack mobile MVP (**Qimmah / قمة**) within the planned five-stage timeline.

The project provided practical hands-on experience in:
- Full-stack mobile and REST API development (Flutter + Flask).
- Relational and geospatial data modeling (MySQL + GeoJSON).
- Secure authentication, OTP verification, password recovery, and role-based authorization.
- Third-party cloud integrations (Resend, Cloudinary, Railway, Aiven).
- Automated testing (`pytest`), API verification (Swagger), and collaborative Git workflows.

Despite challenges related to role permissions, OTP security edge cases, bilingual filter synchronization, and cloud deployment, the team resolved all issues effectively through structured debugging, code reviews, and close collaboration.
