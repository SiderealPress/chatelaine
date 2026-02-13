/**
 * Lobster Skin Package Format — Type Definitions
 *
 * A Lobster Skin is a self-contained package that layers domain-specific
 * identity, memory, tools, jobs, knowledge, and UI onto a base Lobster
 * instance. These types define the manifest format and all sub-structures.
 */

// ─── Manifest ────────────────────────────────────────────────────────────────

/**
 * The top-level manifest file (lobster-skin.json) that declares everything
 * a skin provides. This is the entry point for the installation mechanism.
 */
export interface LobsterSkinManifest {
  /** Package name (lowercase, hyphenated). Used as the skin identifier. */
  name: string;

  /** Semantic version string. */
  version: string;

  /** Human-readable display name. */
  display_name: string;

  /** Short description of the skin's purpose. */
  description: string;

  /** Author or organization name. */
  author: string;

  /** SPDX license identifier. */
  license: string;

  /** URL to the skin's homepage or repository. */
  homepage?: string;

  /** Minimum compatible Lobster version (semver range). */
  lobster_version: string;

  /** Layer declarations — paths to each transformation layer's assets. */
  layers: SkinLayers;

  /** Installation lifecycle scripts. */
  install: InstallConfig;

  /** Optional metadata for discovery and display. */
  metadata?: SkinMetadata;
}

// ─── Layers ──────────────────────────────────────────────────────────────────

/** All six transformation layers a skin can provide. */
export interface SkinLayers {
  identity: IdentityLayer;
  memory: MemoryLayer;
  tools: ToolsLayer;
  jobs: JobsLayer;
  knowledge: KnowledgeLayer;
  ui: UILayer;
}

/**
 * Layer 1: Identity
 * Defines who the AI becomes — personality, tone, name, expertise.
 */
export interface IdentityLayer {
  /** Path to the SOUL.md file that defines the AI's personality. */
  soul: string;

  /**
   * Path to a markdown file whose contents are appended to the Lobster
   * instance's CLAUDE.md (or equivalent operational context). This provides
   * domain-specific behavioral instructions without replacing the base config.
   */
  claude_md_append: string;
}

/**
 * Layer 2: Memory Schema
 * Defines domain-specific data structures for the memory system.
 */
export interface MemoryLayer {
  /** Path to a JSON Schema file defining domain-specific entity types. */
  schema: string;

  /**
   * Seed tags to register with the memory system. These become first-class
   * categories for memory_store and memory_search operations.
   */
  seed_tags: string[];
}

/**
 * Layer 3: Tools
 * Custom MCP tools or tool configurations for the domain.
 */
export interface ToolsLayer {
  /** Path to the MCP tool configuration file. */
  mcp_config: string;

  /** Path to directory containing tool definition JSON files. */
  tool_definitions: string;
}

/**
 * Layer 4: Scheduled Jobs
 * Domain-specific cron jobs for automated workflows.
 */
export interface JobsLayer {
  /** Path to directory containing job definition JSON files. */
  scheduled: string;
}

/**
 * Layer 5: Knowledge Base
 * Domain expertise documents the AI can reference.
 */
export interface KnowledgeLayer {
  /** Path to directory containing knowledge documents (markdown, etc.). */
  documents: string;
}

/**
 * Layer 6: UI Customization
 * Skin-specific styling and page definitions for web frontends.
 */
export interface UILayer {
  /** Path to theme configuration JSON. */
  theme: string;

  /** Path to directory containing page definitions. */
  pages: string;
}

// ─── Installation ────────────────────────────────────────────────────────────

/** Lifecycle scripts for installation and removal. */
export interface InstallConfig {
  /** Script to run before skin installation. Can validate prerequisites. */
  pre_install: string;

  /** Script to run after skin installation. Can perform setup tasks. */
  post_install: string;

  /** Script to run when uninstalling. Must cleanly reverse all changes. */
  uninstall: string;
}

// ─── Metadata ────────────────────────────────────────────────────────────────

/** Discovery and display metadata for the Lobster Shop. */
export interface SkinMetadata {
  /** Searchable tags. */
  tags: string[];

  /** Category for shop browsing. */
  category: string;

  /** Icon identifier (emoji name or icon key). */
  icon: string;

  /** Brand color (hex). */
  color: string;
}

// ─── Job Definition ──────────────────────────────────────────────────────────

/** A scheduled job definition within the jobs layer. */
export interface SkinJobDefinition {
  /** Unique job name (lowercase, hyphenated). */
  name: string;

  /** Human-readable description of what the job does. */
  description: string;

  /** Cron schedule expression. */
  schedule: string;

  /** Whether the job is active. */
  enabled: boolean;

  /**
   * Context/instructions for the Claude instance that runs this job.
   * This is the prompt that tells the AI what to do when the job fires.
   */
  context: string;

  /** Job-specific configuration parameters. */
  config?: Record<string, unknown>;
}

// ─── Tool Definition ─────────────────────────────────────────────────────────

/** A tool definition within the tools layer. */
export interface SkinToolDefinition {
  /** Tool name (snake_case). */
  name: string;

  /** Human-readable description of what the tool does. */
  description: string;

  /** JSON Schema for the tool's parameters. */
  parameters: {
    type: "object";
    properties: Record<string, JSONSchemaProperty>;
    required?: string[];
  };
}

/** A group of related tools. */
export interface SkinToolGroup {
  /** Group name. */
  name: string;

  /** Group description. */
  description: string;

  /** Tool names belonging to this group. */
  tools: string[];
}

/** MCP tool configuration for a skin. */
export interface SkinToolConfig {
  /** Config name. */
  name: string;

  /** Config description. */
  description: string;

  /** Config version. */
  version: string;

  /** Logical groupings of tools. */
  tool_groups: SkinToolGroup[];

  /** Path to directory containing tool definition files. */
  tool_definitions_path: string;
}

// ─── UI Types ────────────────────────────────────────────────────────────────

/** Theme configuration for UI customization. */
export interface SkinTheme {
  name: string;
  description: string;
  colors: Record<string, string>;
  typography: {
    heading_font: string;
    body_font: string;
    accent_font?: string;
  };
  components?: Record<string, Record<string, string>>;
}

/** A page definition within the UI layer. */
export interface SkinPageDefinition {
  /** Unique page identifier. */
  id: string;

  /** URL path (supports route parameters like :id). */
  path: string;

  /** Page title. */
  title: string;

  /** Page description. */
  description: string;

  /** Implementation status. */
  status: "stub" | "implemented";
}

// ─── Utilities ───────────────────────────────────────────────────────────────

/** Subset of JSON Schema used in tool parameter definitions. */
export interface JSONSchemaProperty {
  type: string;
  description?: string;
  enum?: string[];
  default?: unknown;
  format?: string;
  items?: JSONSchemaProperty;
  properties?: Record<string, JSONSchemaProperty>;
  required?: string[];
  minimum?: number;
  maximum?: number;
}

// ─── Installation State ──────────────────────────────────────────────────────

/**
 * Tracks which skins are installed on a Lobster instance.
 * Stored at ~/.lobster/skins.json (or equivalent).
 */
export interface InstalledSkinsRegistry {
  /** List of installed skins. */
  skins: InstalledSkin[];

  /** Timestamp of last modification. */
  last_updated: string;
}

/** Record of an installed skin. */
export interface InstalledSkin {
  /** Skin package name. */
  name: string;

  /** Installed version. */
  version: string;

  /** When the skin was installed. */
  installed_at: string;

  /** Path to the skin package on disk. */
  package_path: string;

  /** Paths of files created/modified during installation (for clean uninstall). */
  installed_files: string[];

  /** Original files that were modified (stored for rollback). */
  backups: BackupRecord[];
}

/** A record of a file backed up during installation. */
export interface BackupRecord {
  /** Original file path. */
  original_path: string;

  /** Path to the backup copy. */
  backup_path: string;
}
