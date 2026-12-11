#!/usr/bin/env bun
import { mkdir, rename } from "node:fs/promises";
import { dirname, join } from "node:path";

export type Release = {
	id: string;
	version: string;
	title: string;
	body: string;
	url: string;
	publishedAt?: string;
};

export type Tool = {
	id: string;
	name: string;
	tags: string[];
	kind: "github" | "markdown";
	repo?: string;
	url?: string;
	displayUrl?: string;
	notesUrlTemplate?: string;
};

type State = { cursors: Record<string, string> };
type Report = {
	tool: Tool;
	releases: Release[];
	latestId?: string;
	error?: string;
};

const configPath = join(import.meta.dir, "release-watch.toml");
const statePath = join(
	process.env.XDG_STATE_HOME ?? join(process.env.HOME ?? "", ".local", "state"),
	"release-watch",
	"cursors.json",
);

function record(value: unknown): value is Record<string, unknown> {
	return typeof value === "object" && value !== null && !Array.isArray(value);
}

export function parseConfig(text: string): Tool[] {
	const parsed = Bun.TOML.parse(text);
	if (!record(parsed) || !Array.isArray(parsed.tool))
		throw new Error("config: expected [[tool]] entries");
	const ids = new Set<string>();
	return parsed.tool.map((entry: unknown, index: number) => {
		if (!record(entry)) throw new Error(`tool ${index + 1}: expected a table`);
		const { id, name, kind, tags, repo, url, display_url, notes_url_template } =
			entry;
		if (typeof id !== "string" || !/^[a-z0-9][a-z0-9-]*$/.test(id))
			throw new Error(`tool ${index + 1}: invalid id`);
		if (ids.has(id)) throw new Error(`tool ${id}: duplicate id`);
		ids.add(id);
		if (typeof name !== "string" || !name.trim())
			throw new Error(`tool ${id}: name is required`);
		if (kind !== "github" && kind !== "markdown")
			throw new Error(`tool ${id}: kind must be github or markdown`);
		if (
			!Array.isArray(tags) ||
			tags.some((tag) => typeof tag !== "string" || !/^[a-z0-9-]+$/.test(tag))
		)
			throw new Error(`tool ${id}: tags must be lowercase names`);
		if (
			kind === "github" &&
			(typeof repo !== "string" || !/^[\w.-]+\/[\w.-]+$/.test(repo))
		)
			throw new Error(`tool ${id}: repo must be owner/name`);
		if (
			kind === "markdown" &&
			(typeof url !== "string" || !url.startsWith("https://"))
		)
			throw new Error(`tool ${id}: url must be HTTPS`);
		if (
			display_url !== undefined &&
			(typeof display_url !== "string" || !display_url.startsWith("https://"))
		)
			throw new Error(`tool ${id}: display_url must be HTTPS`);
		if (
			notes_url_template !== undefined &&
			(kind !== "github" ||
				typeof notes_url_template !== "string" ||
				!notes_url_template.startsWith("https://") ||
				!notes_url_template.includes("{version}"))
		)
			throw new Error(
				`tool ${id}: notes_url_template requires a github source and {version}`,
			);
		return {
			id,
			name,
			kind,
			tags,
			repo,
			url,
			displayUrl: display_url,
			notesUrlTemplate: notes_url_template,
		} as Tool;
	});
}

export function splitMarkdownReleases(
	text: string,
	displayUrl: string,
): Release[] {
	const headings = [
		...text.matchAll(/^##\s+\[?(v?\d+(?:[.][0-9A-Za-z-]+)+)\]?[^\n]*$/gm),
	];
	return headings.map((heading, index) => {
		const version = heading[1] ?? "";
		const end = headings[index + 1]?.index ?? text.length;
		const body = text
			.slice((heading.index ?? 0) + heading[0].length, end)
			.trim();
		const anchor = version.toLowerCase().replace(/[^a-z0-9]+/g, "-");
		return {
			id: version,
			version,
			title: version,
			body,
			url: `${displayUrl}#${anchor}`,
		};
	});
}

export function selectUnseen(releases: Release[], cursor?: string): Release[] {
	if (!cursor) return releases.slice(0, 6).reverse();
	const index = releases.findIndex((release) => release.id === cursor);
	if (index < 0)
		throw new Error(
			`cursor ${cursor} was not found in the source; inspect the source before resetting it`,
		);
	return releases.slice(0, index).reverse();
}

async function getText(url: string): Promise<string> {
	try {
		const response = await fetch(url, {
			headers: {
				"User-Agent": "release-watch",
				Accept: "application/vnd.github+json, text/plain",
			},
			signal: AbortSignal.timeout(20_000),
		});
		if (!response.ok)
			throw new Error(`${response.status} ${response.statusText} from ${url}`);
		return await response.text();
	} catch (error) {
		throw new Error(
			`${url}: ${error instanceof Error ? error.message : String(error)}`,
		);
	}
}

async function fetchGithub(tool: Tool, cursor?: string): Promise<Release[]> {
	const releases: Release[] = [];
	for (let page = 1; page <= 30; page++) {
		const payload = JSON.parse(
			await getText(
				`https://api.github.com/repos/${tool.repo}/releases?per_page=30&page=${page}`,
			),
		);
		if (!Array.isArray(payload))
			throw new Error(
				`GitHub returned an unexpected release list for ${tool.repo}`,
			);
		for (const item of payload) {
			if (item.draft || item.prerelease) continue;
			const id = String(item.id);
			releases.push({
				id,
				version: String(item.tag_name),
				title: String(item.name || item.tag_name),
				body: String(item.body || ""),
				url: String(item.html_url),
				publishedAt: item.published_at,
			});
		}
		if (
			!cursor ||
			releases.some((release) => release.id === cursor) ||
			payload.length < 30
		)
			break;
	}
	if (tool.notesUrlTemplate) {
		const notesUrlTemplate = tool.notesUrlTemplate;
		const pending = selectUnseen(releases, cursor);
		for (const release of pending) {
			const version = release.version.replace(/^v/, "");
			try {
				release.body = await getText(
					notesUrlTemplate.replace("{version}", encodeURIComponent(version)),
				);
				release.url = (tool.displayUrl ?? release.url).replace(
					"{version}",
					encodeURIComponent(version),
				);
			} catch (error) {
				if (!(error instanceof Error) || !error.message.includes(": 404 "))
					throw error;
			}
		}
	}
	return releases;
}

async function fetchReleases(tool: Tool, cursor?: string): Promise<Release[]> {
	if (tool.kind === "github") return fetchGithub(tool, cursor);
	if (!tool.url) throw new Error(`tool ${tool.id}: markdown url is missing`);
	return splitMarkdownReleases(
		await getText(tool.url),
		tool.displayUrl ?? tool.url,
	);
}

async function readState(path: string): Promise<State> {
	const file = Bun.file(path);
	if (!(await file.exists())) return { cursors: {} };
	const parsed = JSON.parse(await file.text());
	if (
		!record(parsed) ||
		!record(parsed.cursors) ||
		Object.values(parsed.cursors).some((value) => typeof value !== "string")
	)
		throw new Error(`${path}: invalid cursor state`);
	return parsed as State;
}

async function writeState(path: string, state: State): Promise<void> {
	await mkdir(dirname(path), { recursive: true });
	const temp = `${path}.${process.pid}.tmp`;
	await Bun.write(temp, `${JSON.stringify(state, null, 2)}\n`);
	await rename(temp, path);
}

function usage(): string {
	return `Usage: release-watch <report|list> [--tool ID ...] [--tag TAG ...] [--json] [--peek]\n\nReport shows unseen releases and advances each successful tool's cursor.\nA new tool starts with its latest six releases. --peek leaves cursors unchanged.\n--config PATH and --state PATH override the default paths for testing or backfill.`;
}

function options(args: string[]): {
	command: string;
	tools: string[];
	tags: string[];
	json: boolean;
	peek: boolean;
	config: string;
	state: string;
} {
	const first = args[0] ?? "report";
	const result = {
		command: first === "--help" || first === "-h" ? "help" : first,
		tools: [] as string[],
		tags: [] as string[],
		json: false,
		peek: false,
		config: configPath,
		state: statePath,
	};
	if (!new Set(["report", "list", "help"]).has(result.command))
		throw new Error(`unknown command: ${result.command}\n${usage()}`);
	for (let i = 1; i < args.length; i++) {
		const arg = args[i] ?? "";
		if (arg === "--help" || arg === "-h") {
			result.command = "help";
			continue;
		}
		if (
			arg === "--tool" ||
			arg === "--tag" ||
			arg === "--config" ||
			arg === "--state"
		) {
			const value = args[++i];
			if (!value || value.startsWith("--"))
				throw new Error(`${arg} needs a value`);
			if (arg === "--tool") result.tools.push(value);
			else if (arg === "--tag") result.tags.push(value);
			else if (arg === "--config") result.config = value;
			else result.state = value;
		} else if (arg === "--json") result.json = true;
		else if (arg === "--peek") result.peek = true;
		else throw new Error(`unknown option: ${arg}\n${usage()}`);
	}
	return result;
}

export async function run(args: string[]): Promise<number> {
	const opts = options(args);
	if (opts.command === "help") {
		console.log(usage());
		return 0;
	}
	const tools = parseConfig(await Bun.file(opts.config).text());
	const unknown = opts.tools.filter(
		(id) => !tools.some((tool) => tool.id === id),
	);
	if (unknown.length) throw new Error(`unknown tool: ${unknown.join(", ")}`);
	const chosen = tools.filter(
		(tool) =>
			(!opts.tools.length || opts.tools.includes(tool.id)) &&
			(!opts.tags.length || opts.tags.some((tag) => tool.tags.includes(tag))),
	);
	if (!chosen.length) throw new Error("no tools match the requested tags");
	if (opts.command === "list") {
		if (opts.json) console.log(JSON.stringify(chosen, null, 2));
		else
			for (const tool of chosen)
				console.log(
					`${tool.id.padEnd(16)} ${tool.name.padEnd(20)} ${tool.kind.padEnd(9)} ${tool.tags.join(", ")}`,
				);
		return 0;
	}
	const state = await readState(opts.state);
	const reports: Report[] = [];
	for (const tool of chosen) {
		try {
			const releases = await fetchReleases(tool, state.cursors[tool.id]);
			const latest = releases[0];
			if (!latest) throw new Error("source has no release notes");
			const unseen = selectUnseen(releases, state.cursors[tool.id]);
			reports.push({ tool, releases: unseen, latestId: latest.id });
			if (!opts.peek) state.cursors[tool.id] = latest.id;
		} catch (error) {
			reports.push({
				tool,
				releases: [],
				error: error instanceof Error ? error.message : String(error),
			});
		}
	}
	if (!opts.peek) await writeState(opts.state, state);
	if (opts.json) console.log(JSON.stringify(reports, null, 2));
	else
		for (const report of reports) {
			if (report.error) {
				console.log(`${report.tool.name}: ERROR — ${report.error}`);
				continue;
			}
			console.log(
				`${report.tool.name}: ${report.releases.length ? `${report.releases.length} release(s)` : "up to date"}`,
			);
			for (const release of report.releases)
				console.log(
					`\n  ${release.version} — ${release.title}\n  ${release.url}\n${release.body.trim()}\n`,
				);
		}
	return reports.some((report) => report.error) ? 1 : 0;
}

if (import.meta.main) {
	try {
		process.exitCode = await run(process.argv.slice(2));
	} catch (error) {
		console.error(
			`release-watch: ${error instanceof Error ? error.message : String(error)}`,
		);
		process.exitCode = 1;
	}
}
