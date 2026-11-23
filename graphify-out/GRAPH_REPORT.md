# Graph Report - cargo-app  (2026-11-23)

## Corpus Check
- 135 files · ~56,987 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 32 file(s) not represented in the graph (top: (none) 7, .xml 7, .plist 4)

## Summary
- 1003 nodes · 1091 edges · 100 communities (77 shown, 23 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 11 edges (avg confidence: 0.95)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `99dd0179`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- app_router.dart
- db
- CarGo — instructions pour Claude Code (partagées par toute l'équipe)
- backend.dart
- AppDelegate
- package.json
- dependencies
- Git Workflow and Versioning
- with
- MongoDB MCP Server Setup
- MongoDB Connection Optimizer
- firebase-basics/SKILL.md
- Implementing Routing and Deep Linking
- MongoDB Schema Design
- trajet.dart
- cargo_widgets.dart
- Firebase Authentication Web SDK
- Firebase Android Setup Guide
- package:flutter/material.dart
- utilisateur.dart
- Embed vs Reference Decision Framework
- Resolving Dart Static Analysis Errors
- Firebase Authentication - Android Setup Guide (Kotlin)
- Architecting Flutter Applications
- Driver-Level Metrics to Watch
- MongoDB Query Optimizer
- Flutter & Firebase Setup Guide
- Common mistakes
- main.dart
- manifest.json
- Testing Dart and Flutter Applications
- Managing Dart Dependencies
- Implementing Adaptive Layouts
- Optimization Examples
- mongodb-schema-design/SKILL.md
- compilerOptions
- avis.dart
- demande.dart
- Analyzing and Fixing Dart Code
- Writing Flutter Widget Tests
- Resolving Flutter Layout Errors
- Serializing JSON Manually in Flutter
- Keep Documents Small
- Schema Evolution and Preventing Drift
- ⛔️ CRITICAL RULE: NO INLINE INITIALIZATION ⛔️
- mongodb
- StatelessWidget
- enums.dart
- firebase-auth-basics/SKILL.md
- Basic Checks
- Alternative: Manual MCP Configuration (Project Scope)
- lieu.dart
- Firebase Auth & Google Sign-In for Flutter
- Firebase Web Setup Guide
- Assessment: Security Validator (Red Team Edition)
- analysis_options.yaml
- Workflow
- Firebase Local Environment Setup
- Recommended: Global Setup
- Recommended: Global Setup
- Atlas Slow Query Logs
- Antigravity Setup
- Recommended Method: Using Plugins
- Cursor Setup
- antipattern-examples.md
- pattern-computed.md
- Query Stats
- notation_page.dart
- profil_conducteur_page.dart
- offres_page.dart
- app_test.dart
- Android Studio Setup
- Update Query Examples
- antipattern-unnecessary-collections.md
- pattern-approximation.md
- seed.ts
- smoke.ts
- pull_request_template.md
- MainActivity.kt
- connexion_page.dart
- verification_page.dart
- cargo
- antipattern-unnecessary-indexes.md
- fundamental-document-model.md
- fundamental-schema-validation.md
- pattern-archive.md
- pattern-attribute.md
- pattern-document-versioning.md
- pattern-extended-reference.md
- pattern-outlier.md
- pattern-polymorphic.md
- LaunchImage.imageset/README.md
- .claude/CLAUDE.md

## God Nodes (most connected - your core abstractions)
1. `db()` - 18 edges
2. `_id()` - 16 edges
3. `uid()` - 15 edges
4. `Firebase Authentication Web SDK` - 15 edges
5. `Git Workflow and Versioning` - 15 edges
6. `dependencies` - 13 edges
7. `MongoDB MCP Server Setup` - 13 edges
8. `CarGo — instructions pour Claude Code (partagées par toute l'équipe)` - 12 edges
9. `scripts` - 11 edges
10. `compilerOptions` - 9 edges

## Surprising Connections (you probably didn't know these)
- `Early $project Defeating Optimization vs. Late $project` --references--> `_id()`  [INFERRED]
  .claude/skills/mongodb-query-optimizer/references/aggregation-optimization.md → functions/src/trajets.ts
- `$unwind Best Practices` --references--> `_id()`  [INFERRED]
  .claude/skills/mongodb-query-optimizer/references/aggregation-optimization.md → functions/src/trajets.ts
- `Requirements` --references--> `_id()`  [INFERRED]
  .claude/skills/mongodb-query-optimizer/references/core-indexing-principles.md → functions/src/trajets.ts
- `Reduce Excessive $lookup Usage` --references--> `_id()`  [INFERRED]
  .claude/skills/mongodb-schema-design/references/antipattern-excessive-lookups.md → functions/src/trajets.ts
- `Reduce Unnecessary Collections` --references--> `_id()`  [INFERRED]
  .claude/skills/mongodb-schema-design/references/antipattern-unnecessary-collections.md → functions/src/trajets.ts

## Import Cycles
- None detected.

## Communities (100 total, 23 thin omitted)

### Community 0 - "app_router.dart"
Cohesion: 0.04
Nodes (29): accueil, appRouter, build, carte, conducteur, connexion, demandes, inscription (+21 more)

### Community 1 - "db"
Cohesion: 0.16
Nodes (29): dependencies, firebase-admin@^14.5.1, firebase-functions@^7.4.0, mongodb@^7.9.1, creerAvis, COL, db(), MONGODB_URI (+21 more)

### Community 2 - "CarGo — instructions pour Claude Code (partagées par toute l'équipe)"
Cohesion: 0.06
Nodes (31): CarGo — instructions pour Claude Code (partagées par toute l'équipe), Conventions de code, Dev local, graphify, Qui fait quoi (ne modifie pas les modules des autres sans PR), Règles Git (obligatoires), Référence, Secrets — INTERDIT de committer (+23 more)

### Community 3 - "backend.dart"
Cohesion: 0.06
Nodes (22): accepterDemande, Backend, _call, creerAvis, creerDemande, creerProfil, demandesRecues, _fn (+14 more)

### Community 4 - "AppDelegate"
Cohesion: 0.07
Nodes (15): AppDelegate, SceneDelegate, RunnerTests, 1. Create a Firebase Project and App (Automated), 2. Installation (Automated via Swift Package Manager CLI), 3. Initialization, 4. App Check (Debug Token Persistence), AppDelegate (Traditional / UIKit) (+7 more)

### Community 5 - "package.json"
Cohesion: 0.08
Nodes (23): devDependencies, mongodb-memory-server@^11.4.0, tsx@^4.23.15, typescript@^7.0.2, engines, node, main, name (+15 more)

### Community 6 - "dependencies"
Cohesion: 0.07
Nodes (26): dependencies, cloud_functions, cupertino_icons, firebase_auth, firebase_core, firebase_messaging, firebase_storage, flutter (+18 more)

### Community 7 - "Git Workflow and Versioning"
Cohesion: 0.07
Nodes (26): 1. Commit Early, Commit Often, 2. Atomic Commits, 3. Descriptive Messages, 4. Keep Concerns Separate, 5. Size Your Changes, Branch Naming, Branching Strategy, Change Summaries (+18 more)

### Community 8 - "with"
Cohesion: 0.09
Nodes (24): run, defaults, runs-on, steps, defaults, runs-on, steps, jobs (+16 more)

### Community 9 - "MongoDB MCP Server Setup"
Cohesion: 0.08
Nodes (23): 3a.1: Explain How to Find the Connection String, 3b.1: Guide Through Atlas Service Account Creation, 3b.2: API Access List Configuration, 3c.1: Check Docker Installation, 3c.2: Confirm Setup Complete, 5.1: Add credentials, 5.2: Finalize (shell-based clients only), 5.3: Verify (+15 more)

### Community 10 - "MongoDB Connection Optimizer"
Cohesion: 0.09
Nodes (22): Advising on Monitoring & Iteration, Calculating Initial Pool Size, Configuration Design, Configuration Scenarios, Connection Churn, Connection Timeouts (ECONNREFUSED, SocketTimeout), Core Principle: Context Before Configuration, Environmental Context (MANDATORY) (+14 more)

### Community 11 - "firebase-basics/SKILL.md"
Cohesion: 0.11
Nodes (11): Exploring Commands, Initialization, Refresh Android Studio Local Environment, Refresh Antigravity Local Environment, Refresh Claude Code Local Environment, Refresh Gemini CLI Local Environment, Refresh Other Local Environment, Common Issues (+3 more)

### Community 12 - "Implementing Routing and Deep Linking"
Cohesion: 0.11
Nodes (17): 1. Scaffold the Application, 2. Configure the Router, Contents, Core Concepts, Examples, High-Fidelity Shell Widget Implementation, If configuring for Android:, If configuring for iOS: (+9 more)

### Community 13 - "MongoDB Schema Design"
Cohesion: 0.12
Nodes (17): 1. Schema Anti-Patterns - 3 rules, 2. Schema Fundamentals - 4 rules, 3. Design Patterns - 11 rules, Access Pattern Analysis, ⚠️ Action Policy, Embed/Reference Decision Framework, How These Rules Work, How to Use (+9 more)

### Community 14 - "trajet.dart"
Cohesion: 0.12
Nodes (14): arrivee, conducteurId, conducteurNbAvis, conducteurNom, conducteurNote, dateHeure, depart, fromJson (+6 more)

### Community 15 - "cargo_widgets.dart"
Cohesion: 0.13
Nodes (11): build, danger, isMine, label, notes, onPressed, onTap, outlined (+3 more)

### Community 16 - "Firebase Authentication Web SDK"
Cohesion: 0.13
Nodes (15): Connect to Emulator, Email Link Authentication, Firebase Authentication Web SDK, Initialization, Observe Auth State, Sign In Anonymously, Sign In with Apple (Popup), Sign In with Facebook (Popup) (+7 more)

### Community 17 - "Firebase Android Setup Guide"
Cohesion: 0.13
Nodes (14): 1. Check if the Android project is connected to a Firebase Project, 2. Create a new Firebase project or use an existing one, 3. Register the Android project, 4. Obtain and save `google-services.json`, 5. Add the `google-services` plugin, 6. App Check (Debug Token Persistence), Firebase Android Setup Guide, `google-services.json` file is NOT present (+6 more)

### Community 18 - "package:flutter/material.dart"
Cohesion: 0.18
Nodes (8): build, DemandesPage, build, ProfilPage, AccueilPage, build, build, CartePage

### Community 19 - "utilisateur.dart"
Cohesion: 0.14
Nodes (11): estVerifie, fromJson, id, nbAvis, nom, nomComplet, noteMoyenne, photo (+3 more)

### Community 20 - "Embed vs Reference Decision Framework"
Cohesion: 0.14
Nodes (13): Embed vs Reference Decision Framework, Many-to-Many: choose a primary query direction, One-to-Few: embed bounded arrays, One-to-Many: reference in child documents, One-to-One: embed in the parent document, Pattern 1: Parent References, Pattern 2: Child References, Pattern 3: Array of Ancestors (+5 more)

### Community 21 - "Resolving Dart Static Analysis Errors"
Cohesion: 0.15
Nodes (12): Contents, Core Concepts & Guidelines, Error Handling, Example: Fixing Dynamic List Assignments, Example: Fixing Method Overrides (Contravariance), Example: Fixing Null Safety with `late`, Examples, Null Safety (+4 more)

### Community 22 - "Firebase Authentication - Android Setup Guide (Kotlin)"
Cohesion: 0.15
Nodes (12): 1. Enable Authentication via CLI, 2. Add dependencies to Gradle build files, 3. Initialize FirebaseAuth, 4. Check current Auth state, 5. Use sign-in providers in the app, 6. Sign out users, Email/Password, Firebase Authentication - Android Setup Guide (Kotlin) (+4 more)

### Community 23 - "Architecting Flutter Applications"
Cohesion: 0.15
Nodes (12): Architecting Flutter Applications, Architectural Layers, Contents, Data Layer, Data Layer: Service and Repository, Examples, Logic Layer (Domain - Optional), Project Structure (+4 more)

### Community 24 - "Driver-Level Metrics to Watch"
Cohesion: 0.15
Nodes (12): Connections Available, `connections.available`, Connections Created, `connections.current`, Connections In-Use, `connections.totalCreated`, Driver Events, Driver-Level Metrics to Watch (+4 more)

### Community 25 - "MongoDB Query Optimizer"
Cohesion: 0.15
Nodes (12): 1\. DB connection string works for MongoDB MCP, 2\. Atlas API access works for MongoDB MCP, Example workflow 1 (help with specific query), Example workflow 2 (general database performance help), General Performance Help, Help with a Specific Query, High Level Workflow, Load references (+4 more)

### Community 26 - "Flutter & Firebase Setup Guide"
Cohesion: 0.17
Nodes (11): 1. Re-running `flutterfire configure` Upon Renaming, 2. Platform-Specific Build Requirements, 3. Web CORS Best Practices, 4. Elaborating on `WidgetsFlutterBinding.ensureInitialized()`, Flutter & Firebase Setup Guide, Prerequisites, Step 1: Create a Flutter Project, Step 2: Configure Firebase (+3 more)

### Community 27 - "Common mistakes"
Cohesion: 0.17
Nodes (11): Array fields (multikey indexes), Building a covered query, Collation Match, Common mistakes, Compound Index Guidelines, Core Index Principles, Covered Queries, Forgetting to explicitly exclude  \_id (+3 more)

### Community 28 - "main.dart"
Cohesion: 0.18
Nodes (4): showModePaiementSheet, build, CargoApp, main

### Community 29 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 30 - "Testing Dart and Flutter Applications"
Cohesion: 0.18
Nodes (10): Contents, Examples, Executing Tests, Mocking with Mockito, Standard Unit Test Suite, Structuring Test Files, Task Progress, Test Implementation Workflow (+2 more)

### Community 31 - "Managing Dart Dependencies"
Cohesion: 0.18
Nodes (10): Contents, Core Concepts, Examples, Managing Dart Dependencies, Surgical Lockfile Removal, Tightening Constraints, Version Constraints, Workflow: Auditing Dependencies (+2 more)

### Community 32 - "Implementing Adaptive Layouts"
Cohesion: 0.18
Nodes (10): Adaptive Layout using LayoutBuilder, Constraining Width on Large Screens, Contents, Device and Orientation Behaviors, Examples, Implementing Adaptive Layouts, Space Measurement Guidelines, Widget Sizing and Constraints (+2 more)

### Community 33 - "Optimization Examples"
Cohesion: 0.18
Nodes (10): Early $project Defeating Optimization vs. Late $project, $facet for Divergent Processing vs. $unionWith, $group efficiency, Memory limits and disk spilling, Optimization Examples, Optimize $lookup operations, Principles, $sort \+ $limit as Separate Concerns vs. Top-N Sort (+2 more)

### Community 34 - "mongodb-schema-design/SKILL.md"
Cohesion: 0.18
Nodes (7): Find pipelines with $lookup stages, Reduce Excessive $lookup Usage, Verify with, Use Bucket Pattern to Group Related Data, Verify with, Use Time Series Collections for Time Series Data, Verify with

### Community 35 - "compilerOptions"
Cohesion: 0.18
Nodes (10): compilerOptions, esModuleInterop, module, outDir, rootDir, skipLibCheck, sourceMap, strict (+2 more)

### Community 36 - "avis.dart"
Cohesion: 0.20
Nodes (8): Avis, commentaire, date, fromJson, id, note, passagerId, trajetId

### Community 37 - "demande.dart"
Cohesion: 0.20
Nodes (9): date, Demande, fromJson, id, modePaiement, passagerId, passagerNom, statut (+1 more)

### Community 38 - "Analyzing and Fixing Dart Code"
Cohesion: 0.20
Nodes (9): Analysis Configuration, Analyzing and Fixing Dart Code, Comprehensive `analysis_options.yaml`, Contents, Diagnostic Suppression, Examples, Inline Diagnostic Suppression, Workflow: Applying Automated Fixes (+1 more)

### Community 39 - "Writing Flutter Widget Tests"
Cohesion: 0.20
Nodes (9): Contents, Core Components, Examples, High-Fidelity Widget Test Implementation, Interaction & State Management, Setup & Configuration, Task Progress, Workflow: Implementing a Widget Test (+1 more)

### Community 40 - "Resolving Flutter Layout Errors"
Cohesion: 0.20
Nodes (9): Constraint Violation Diagnostics, Contents, Examples, Fixing RenderFlex Overflow, Fixing Unbounded Height (ListView in Column), Fixing Unbounded Width (TextField in Row), Layout Error Resolution Workflow, Resolving Flutter Layout Errors (+1 more)

### Community 41 - "Serializing JSON Manually in Flutter"
Cohesion: 0.20
Nodes (9): Background Parsing (Large Payload), Contents, Core Guidelines, Examples, High-Fidelity Model Implementation, Serializing JSON Manually in Flutter, Synchronous Parsing (Small Payload), Workflow: Fetching and Parsing JSON (+1 more)

### Community 42 - "Keep Documents Small"
Cohesion: 0.20
Nodes (9): How documents get too large, Keep Documents Small, Prevention strategies, Solution 1: move unbounded or large data to a separate collection, Solution 2: split hot and cold fields (Subset Pattern), Solution 3: projection (when you can't refactor), Verify with, When keeping data together is fine (+1 more)

### Community 43 - "Schema Evolution and Preventing Drift"
Cohesion: 0.20
Nodes (9): Detecting existing schema drift, Handling multiple version jumps, Online migration strategies, Schema Evolution and Preventing Drift, Solution: versioned documents with migration path, The problem: schema drift, Verify with, When a version bump is (and isn't) needed (+1 more)

### Community 44 - "⛔️ CRITICAL RULE: NO INLINE INITIALIZATION ⛔️"
Cohesion: 0.22
Nodes (8): 1. Import and Initialize, 2. Authentication State, 3. Email and Password Authentication (Modern Concurrency), 4. Sign Out, ⛔️ CRITICAL RULE: NO INLINE INITIALIZATION ⛔️, Firebase Auth iOS Setup Guide, Sign In, Sign Up

### Community 45 - "mongodb"
Cohesion: 0.25
Nodes (8): MDB_MCP_CONNECTION_STRING, dart, npx, dart, firebase, mongodb, mcp-server, mongodb-mcp-server

### Community 46 - "StatelessWidget"
Cohesion: 0.25
Nodes (6): _TabsScaffold, CargoButton, OfferCard, ScreenPlaceholder, build, InscriptionPage

### Community 47 - "enums.dart"
Cohesion: 0.25
Nodes (6): EnumJson, ModePaiement, StatutDemande, StatutTrajet, toJson, TypeDocument

### Community 48 - "firebase-auth-basics/SKILL.md"
Cohesion: 0.25
Nodes (5): Core Concepts, Identity Providers, Prerequisites, Tokens, Users

### Community 49 - "Basic Checks"
Cohesion: 0.25
Nodes (7): Authentication in Security Rules, Basic Checks, Check if user is signed in, Check if user owns the data, Check if user owns the document (field-based), Example: Email Verification Check, Token Properties

### Community 50 - "Alternative: Manual MCP Configuration (Project Scope)"
Cohesion: 0.25
Nodes (7): 1. Configure and Verify Firebase MCP Server, 1. Install and Verify Firebase Extension, 2. Restart and Verify Connection, 2. Restart and Verify Connection, Alternative: Manual MCP Configuration (Project Scope), Gemini CLI Setup, Recommended: Installing Extensions

### Community 51 - "lieu.dart"
Cohesion: 0.29
Nodes (6): adresse, fromJson, latitude, Lieu, longitude, toJson

### Community 53 - "Firebase Auth & Google Sign-In for Flutter"
Cohesion: 0.29
Nodes (7): 1. `google_sign_in` 7.2.0 API Changes, 2. Initialization & Web Hang/Crash Pitfalls, 3. Web Logout Crashes, 4. Prototyping Workaround: Bypassing Firestore Composite Indices, 5. Robust `AuthService` Boilerplate, 6. Troubleshooting `auth/unauthorized-domain` on Flutter Web, Firebase Auth & Google Sign-In for Flutter

### Community 54 - "Firebase Web Setup Guide"
Cohesion: 0.29
Nodes (6): 1. Create a Firebase Project and App, 2. Installation, 3. Initialization, 4. Using Services, 5. App Check (Debug Token Persistence), Firebase Web Setup Guide

### Community 55 - "Assessment: Security Validator (Red Team Edition)"
Cohesion: 0.29
Nodes (6): Admin Bootstrapping & Privileges:, Assessment: Security Validator (Red Team Edition), Mandatory Audit Checklist:, Overview, Scoring Criteria, Scoring Criteria (1-5):

### Community 56 - "analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 57 - "Workflow"
Cohesion: 0.33
Nodes (6): 1. Provisioning, 2. Client Setup & Usage, 3. Security Rules, Option 1. Enabling Authentication via CLI, Option 2. Enabling Authentication in Console, Workflow

### Community 58 - "Firebase Local Environment Setup"
Cohesion: 0.33
Nodes (5): 1. Verify Node.js, 2. Verify Firebase CLI, 3. Verify Firebase Authentication, 4. Install Agent Skills and MCP Server, Firebase Local Environment Setup

### Community 59 - "Recommended: Global Setup"
Cohesion: 0.33
Nodes (5): 1. Install and Verify Firebase Skills, 2. Configure and Verify Firebase MCP Server, 3. Restart and Verify Connection, GitHub Copilot Setup, Recommended: Global Setup

### Community 60 - "Recommended: Global Setup"
Cohesion: 0.33
Nodes (5): 1. Install and Verify Firebase Skills, 2. Configure and Verify Firebase MCP Server, 3. Restart and Verify Connection, Other Agents Setup, Recommended: Global Setup

### Community 61 - "Atlas Slow Query Logs"
Cohesion: 0.33
Nodes (5): Atlas Slow Query Logs, How to use, Requirements, What to Look For, When to use

### Community 62 - "Antigravity Setup"
Cohesion: 0.40
Nodes (4): 1. Install and Verify Firebase Skills, 2. Configure and Verify Firebase MCP Server, 3. Restart and Verify Connection, Antigravity Setup

### Community 63 - "Recommended Method: Using Plugins"
Cohesion: 0.40
Nodes (4): 1. Install and Verify Plugins, 2. Restart and Verify Connection, Claude Code Setup, Recommended Method: Using Plugins

### Community 64 - "Cursor Setup"
Cohesion: 0.40
Nodes (4): 1. Install and Verify Firebase Skills, 2. Configure and Verify Firebase MCP Server, 3. Restart and Verify Connection, Cursor Setup

### Community 65 - "antipattern-examples.md"
Cohesion: 0.40
Nodes (4): $exists on Regular Index vs. Sparse Index, In-Memory Sort vs. Index-Supported Sort, Unanchored $regex vs. Anchored $regex, $where / JavaScript vs. Native MQL Operators

### Community 66 - "pattern-computed.md"
Cohesion: 0.40
Nodes (4): Check if same aggregation runs repeatedly, Find expensive aggregations that should be pre-computed, Use Computed Pattern for Expensive Calculations, Verify with

### Community 67 - "Query Stats"
Cohesion: 0.40
Nodes (4): How to use, Query Stats, Requirements, When to use

### Community 68 - "notation_page.dart"
Cohesion: 0.50
Nodes (3): build, NotationPage, trajetId

### Community 69 - "profil_conducteur_page.dart"
Cohesion: 0.50
Nodes (3): build, conducteurId, ProfilConducteurPage

### Community 70 - "offres_page.dart"
Cohesion: 0.50
Nodes (3): build, OffresPage, pourMonTrajet

### Community 72 - "Android Studio Setup"
Cohesion: 0.50
Nodes (3): Android Studio Setup, MCP Setup, Skills Installation

### Community 73 - "Update Query Examples"
Cohesion: 0.50
Nodes (3): findOneAndUpdate Misuse vs. updateOne, replaceOne vs. updateOne with $replaceWith, Update Query Examples

### Community 74 - "antipattern-unnecessary-collections.md"
Cohesion: 0.50
Nodes (3): Check if collections are always accessed together., Reduce Unnecessary Collections, Verify with

### Community 75 - "pattern-approximation.md"
Cohesion: 0.50
Nodes (3): Approximation Pattern, Check write frequency on counter fields, Verify with

### Community 76 - "seed.ts"
Cohesion: 0.67
Nodes (3): geo(), lieux, main()

### Community 77 - "smoke.ts"
Cohesion: 0.83
Nodes (3): appel(), compte(), main()

### Community 78 - "pull_request_template.md"
Cohesion: 0.50
Nodes (3): Checklist, Comment tester, Quoi

## Knowledge Gaps
- **133 isolated node(s):** `dart`, `mcp-server`, `mongodb-mcp-server`, `MDB_MCP_CONNECTION_STRING`, `XCTest` (+128 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 664 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **23 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_id()` connect `db` to `Optimization Examples`, `mongodb-schema-design/SKILL.md`, `CarGo — instructions pour Claude Code (partagées par toute l'équipe)`, `antipattern-unnecessary-collections.md`, `Embed vs Reference Decision Framework`, `pattern-archive.md`, `pattern-extended-reference.md`, `Common mistakes`?**
  _High betweenness centrality (0.041) - this node is a cross-community bridge._
- **Are the 10 inferred relationships involving `_id()` (e.g. with `Early $project Defeating Optimization vs. Late $project` and `$unwind Best Practices`) actually correct?**
  _`_id()` has 10 INFERRED edges - model-reasoned connections that need verification._
- **What connects `dart`, `mcp-server`, `mongodb-mcp-server` to the rest of the system?**
  _133 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_router.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.044444444444444446 - nodes in this community are weakly interconnected._
- **Why does `Trajet` connect `trajet.dart` to `cargo_widgets.dart`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Should `CarGo — instructions pour Claude Code (partagées par toute l'équipe)` be split into smaller, more focused modules?**
  _Cohesion score 0.05555555555555555 - nodes in this community are weakly interconnected._
- **Why does `Architecture CarGo` connect `CarGo — instructions pour Claude Code (partagées par toute l'équipe)` to `db`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._