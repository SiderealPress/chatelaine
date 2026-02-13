# Chatelaine

**A Lobster Skin for social hosting.** The first implementation of the Lobster Skin architecture.

Chatelaine transforms a base [Lobster](https://github.com/SiderealPress/Lobster) instance into a gracious, perceptive social coordinator — optimized for planning parties, dating events, galas, weddings, fundraisers, and any gathering that demands careful guest curation and thoughtful coordination.

---

## The Lobster Skin Architecture

A **Lobster Skin** is a self-contained package that layers domain-specific capabilities onto a base Lobster instance. Think of it as a theme and plugin system combined: it transforms *who* the AI is, *what* it knows, *what tools* it has, and *how* it looks — all without modifying the Lobster core.

### Design Principles

- **Additive, not destructive.** A skin overlays onto Lobster; it never replaces the base system. Core message handling, inbox management, and infrastructure remain untouched.
- **Reversible.** Every installation can be cleanly undone. Uninstalling a skin restores the Lobster instance to its pre-skin state.
- **Self-contained.** Everything a skin needs lives in one package directory with a single manifest entry point.
- **Composable.** The architecture is designed so that, in the future, multiple skins could coexist or be layered (though v0.1 supports one skin at a time).

### The Manifest

Every skin has a `lobster-skin.json` manifest at its root. This file declares:

- Package identity (name, version, author, license)
- Lobster version compatibility
- Paths to each transformation layer
- Installation lifecycle scripts
- Metadata for discovery (tags, category, icon, color)

```json
{
  "name": "chatelaine",
  "version": "0.1.0",
  "display_name": "Chatelaine",
  "lobster_version": ">=0.1.0",
  "layers": { ... },
  "install": { ... },
  "metadata": { ... }
}
```

See [`lobster-skin.json`](./lobster-skin.json) for the full manifest.

---

## The Six Transformation Layers

A skin can provide up to six layers. Each layer transforms a different aspect of the Lobster instance.

### Layer 1: Identity

**What it does:** Defines who the AI becomes — its personality, name, tone, expertise, and behavioral boundaries.

**Files:**
- `skin/identity/SOUL.md` — The AI's personality definition. Replaces the base Lobster identity.
- `skin/identity/CLAUDE_APPEND.md` — Domain-specific operational context appended to the instance's `CLAUDE.md`. Provides behavioral instructions without replacing the base configuration.

**Chatelaine's identity:** A warm, perceptive social coordinator named after the French word for the keeper of a grand household. Combines organizational precision with social intelligence. See [`SOUL.md`](./skin/identity/SOUL.md).

---

### Layer 2: Memory Schema

**What it does:** Defines domain-specific data structures for the memory system. Gives the AI a structured vocabulary for storing and retrieving domain knowledge.

**Files:**
- `skin/memory/schema.json` — JSON Schema defining entity types (events, guests, venues, RSVPs, seating charts, etc.)

**Chatelaine's schema** defines five core entity types:
- **Event** — A social gathering with type, date, venue, capacity, budget, and status tracking
- **Guest** — A person with contact info, dietary needs, social notes, interests, compatibility data, and vetting status
- **Venue** — A location with capacity, amenities, restrictions, and cost information
- **RSVP** — A record linking a guest to an event with status, plus-ones, and table assignment
- **Seating Chart** — Table definitions with guest assignments and placement rationale

See [`schema.json`](./skin/memory/schema.json) for the full schema.

---

### Layer 3: Tools

**What it does:** Extends the Lobster MCP server with domain-specific tools. These are callable functions the AI can use to perform specialized operations.

**Files:**
- `skin/tools/mcp-config.json` — Tool group configuration
- `skin/tools/definitions/*.json` — Individual tool definitions with JSON Schema parameters

**Chatelaine's tool groups:**

| Group | Tools | Purpose |
|-------|-------|---------|
| Guest Management | `guest_add`, `guest_update`, `guest_search`, `guest_remove`, `guest_tag`, `guest_vet` | Managing the guest database and vetting workflow |
| Event Management | `event_create`, `event_update`, `event_list`, `event_timeline` | Creating and managing events |
| RSVP Tracking | `rsvp_invite`, `rsvp_update`, `rsvp_summary`, `rsvp_follow_up` | Tracking invitations and responses |
| Seating | `seating_create`, `seating_assign`, `seating_suggest`, `seating_view` | Managing seating arrangements with AI suggestions |
| Social Graph | `connection_note`, `compatibility_check`, `suggest_introductions` | Understanding and leveraging guest relationships |

See [`skin/tools/`](./skin/tools/) for full definitions.

---

### Layer 4: Scheduled Jobs

**What it does:** Provides domain-specific cron jobs that run automatically. Each job definition includes a schedule, context prompt, and configuration.

**Files:**
- `skin/jobs/*.json` — Job definitions with cron schedules

**Chatelaine's scheduled jobs:**

| Job | Schedule | Purpose |
|-----|----------|---------|
| `rsvp-follow-up` | Daily 10am | Nudge guests who haven't responded to invitations |
| `event-reminders` | Daily 9am | Send reminders at 7 days, 1 day, and day-of |
| `post-event-thanks` | Daily 11am | Send personalized thank-yous after events |
| `event-prep-checklist` | Daily 8am | Generate and track preparation checklists for upcoming events |

See [`skin/jobs/`](./skin/jobs/) for full definitions.

---

### Layer 5: Knowledge Base

**What it does:** Provides domain expertise documents that the AI can reference. These are not prompts — they're reference material the AI draws on when relevant.

**Files:**
- `skin/knowledge/*.md` — Reference documents

**Chatelaine's knowledge base:**
- **Event Planning Checklist** — Comprehensive timeline from 12 weeks out to day-after
- **Guest Vetting Guide** — Principles for curating guest lists, the vouching system, the 70/30 rule
- **Seating Strategies** — Approaches to seating (maximize connections, balanced mix, minimize conflicts, by affinity) with table-size guidance

See [`skin/knowledge/`](./skin/knowledge/) for the full documents.

---

### Layer 6: UI Customization

**What it does:** Defines skin-specific styling and page layouts for Lobster instances that have a web frontend.

**Files:**
- `skin/ui/theme.json` — Colors, typography, and component styling
- `skin/ui/pages/manifest.json` — Page definitions with routes

**Chatelaine's UI** uses an elegant, warm palette (gold primary, slate secondary) with Playfair Display headings and defines six pages: Dashboard, Events, Event Detail, Guest Directory, Guest Profile, and Seating Chart.

See [`skin/ui/`](./skin/ui/) for theme and page definitions.

---

## Installation

### Prerequisites

- A running [Lobster](https://github.com/SiderealPress/Lobster) instance
- Bash shell

### Install

```bash
git clone https://github.com/SiderealPress/chatelaine.git
cd chatelaine
./scripts/install.sh --lobster-root /path/to/your/lobster
```

The installer will:
1. Run pre-install validation checks
2. Install `SOUL.md` to the Lobster root
3. Append skin-specific context to `CLAUDE.md`
4. Copy memory schema, tool definitions, job definitions, knowledge base, and UI assets into `$LOBSTER_ROOT/skins/chatelaine/`
5. Back up any modified files for clean rollback
6. Register the skin in the skins registry
7. Run post-install setup

### Uninstall

```bash
./scripts/uninstall.sh --lobster-root /path/to/your/lobster
```

The uninstaller will:
1. Remove the skin-appended section from `CLAUDE.md`
2. Restore `CLAUDE.md` from backup if available
3. Remove `SOUL.md`
4. Remove all skin data from `$LOBSTER_ROOT/skins/chatelaine/`
5. Clean up registry entries and backups

---

## Repository Structure

```
chatelaine/
├── lobster-skin.json              # Skin manifest (entry point)
├── README.md                      # This file
│
├── skin/                          # The six transformation layers
│   ├── identity/
│   │   ├── SOUL.md                # Layer 1: AI personality definition
│   │   └── CLAUDE_APPEND.md       # Layer 1: Operational context additions
│   │
│   ├── memory/
│   │   └── schema.json            # Layer 2: Domain data structures
│   │
│   ├── tools/
│   │   ├── mcp-config.json        # Layer 3: Tool group configuration
│   │   └── definitions/           # Layer 3: Individual tool schemas
│   │       ├── guest_management.json
│   │       ├── event_management.json
│   │       ├── rsvp_tracking.json
│   │       ├── seating.json
│   │       └── social_graph.json
│   │
│   ├── jobs/                      # Layer 4: Scheduled job definitions
│   │   ├── rsvp-follow-up.json
│   │   ├── event-reminders.json
│   │   ├── post-event-thanks.json
│   │   └── event-prep-checklist.json
│   │
│   ├── knowledge/                 # Layer 5: Domain expertise documents
│   │   ├── event-planning-checklist.md
│   │   ├── guest-vetting-guide.md
│   │   └── seating-strategies.md
│   │
│   └── ui/                        # Layer 6: UI customization
│       ├── theme.json
│       └── pages/
│           └── manifest.json
│
├── scripts/                       # Installation lifecycle
│   ├── install.sh                 # Main installer
│   ├── uninstall.sh               # Clean uninstaller
│   ├── pre-install.sh             # Pre-install validation
│   └── post-install.sh            # Post-install setup
│
└── types/
    └── lobster-skin.d.ts          # TypeScript type definitions
```

---

## Type Definitions

Full TypeScript type definitions for the Lobster Skin package format are available at [`types/lobster-skin.d.ts`](./types/lobster-skin.d.ts). These define:

- `LobsterSkinManifest` — The top-level manifest structure
- `SkinLayers` — All six layer interfaces
- `SkinJobDefinition` — Scheduled job format
- `SkinToolDefinition` / `SkinToolGroup` / `SkinToolConfig` — Tool system types
- `SkinTheme` / `SkinPageDefinition` — UI layer types
- `InstalledSkinsRegistry` / `InstalledSkin` / `BackupRecord` — Installation state tracking

---

## Future: The Lobster Shop

The manifest format is designed with a future "Lobster Shop" in mind — a registry where skins can be discovered, installed, and managed:

```bash
# Future commands (not yet implemented)
lobster skin search "event planning"
lobster skin install chatelaine
lobster skin list
lobster skin update chatelaine
lobster skin uninstall chatelaine
```

The `metadata` section of the manifest (tags, category, icon, color) exists to support browsing and discovery in this future marketplace.

---

## License

MIT
