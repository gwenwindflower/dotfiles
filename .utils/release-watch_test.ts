import { expect, test } from "bun:test";
import { mkdtemp, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import {
	parseConfig,
	run,
	selectUnseen,
	splitMarkdownReleases,
} from "./release-watch.ts";

test("a new tool reports its latest six releases in chronological order", () => {
	const releases = Array.from({ length: 8 }, (_, i) => ({
		id: `v${8 - i}`,
		version: `v${8 - i}`,
		title: `Release ${8 - i}`,
		body: "notes",
		url: `https://example.test/v${8 - i}`,
	}));
	expect(
		selectUnseen(releases, undefined).map((release) => release.id),
	).toEqual(["v3", "v4", "v5", "v6", "v7", "v8"]);
});

test("a cursor reports every later release without consuming other tools", () => {
	const releases = ["v4", "v3", "v2", "v1"].map((id) => ({
		id,
		version: id,
		title: id,
		body: id,
		url: `https://example.test/${id}`,
	}));
	expect(selectUnseen(releases, "v2").map((release) => release.id)).toEqual([
		"v3",
		"v4",
	]);
	expect(() => selectUnseen(releases, "missing")).toThrow("cursor");
});

test("markdown releases keep each version's own notes", () => {
	const releases = splitMarkdownReleases(
		"# Changelog\n\n## 2.1.3\n\nNew feature\n\n### Fixed\n\nBug\n\n## 2.1.2\n\nPrior fix\n",
		"https://example.test/changelog",
	);
	expect(releases.map((release) => release.id)).toEqual(["2.1.3", "2.1.2"]);
	expect(releases[0]?.body).toContain("Bug");
	expect(releases[0]?.body).not.toContain("Prior fix");
});

test("config rejects duplicate identifiers and missing source details", () => {
	expect(() =>
		parseConfig(
			'[[tool]]\nid="gh"\nname="gh"\nkind="github"\nrepo="cli/cli"\ntags=["cli"]\n[[tool]]\nid="gh"\nname="GitHub CLI"\nkind="github"\nrepo="cli/cli"\ntags=["cli"]',
		),
	).toThrow("duplicate");
	expect(() =>
		parseConfig(
			'[[tool]]\nid="mise"\nname="mise"\nkind="markdown"\ntags=["cli"]',
		),
	).toThrow("url");
});

test("reports advance only selected successful tool cursors", async () => {
	const root = await mkdtemp(join(tmpdir(), "release-watch-test-"));
	const config = join(root, "watch.toml");
	const state = join(root, "cursors.json");
	await Bun.write(
		config,
		'[[tool]]\nid="alpha"\nname="Alpha"\nkind="github"\nrepo="example/alpha"\ntags=["cli"]\n[[tool]]\nid="beta"\nname="Beta"\nkind="github"\nrepo="example/beta"\ntags=["cli"]',
	);
	const originalFetch = globalThis.fetch;
	const originalLog = console.log;
	const output: string[] = [];
	console.log = (...args) => output.push(args.join(" "));
	globalThis.fetch = (async (url: string | URL | Request) => {
		const name = String(url).includes("alpha") ? "alpha" : "beta";
		const versions = name === "alpha" ? [3, 2, 1] : [2, 1];
		return Response.json(
			versions.map((version) => ({
				id: `${name}-${version}`,
				tag_name: `v${version}`,
				name: `${name} ${version}`,
				body: `Notes for ${name} ${version}`,
				html_url: `https://example.test/${name}/${version}`,
				draft: false,
				prerelease: false,
			})),
		);
	}) as typeof fetch;
	try {
		expect(
			await run([
				"report",
				"--tool",
				"alpha",
				"--config",
				config,
				"--state",
				state,
				"--json",
			]),
		).toBe(0);
		const first = JSON.parse(output.pop() ?? "");
		expect(
			first[0].releases.map((release: { version: string }) => release.version),
		).toEqual(["v1", "v2", "v3"]);
		expect(JSON.parse(await Bun.file(state).text()).cursors).toEqual({
			alpha: "alpha-3",
		});
		expect(
			await run([
				"report",
				"--tool",
				"alpha",
				"--config",
				config,
				"--state",
				state,
				"--json",
			]),
		).toBe(0);
		expect(JSON.parse(output.pop() ?? "")[0].releases).toEqual([]);
		expect(
			await run([
				"report",
				"--tool",
				"beta",
				"--peek",
				"--config",
				config,
				"--state",
				state,
				"--json",
			]),
		).toBe(0);
		expect(JSON.parse(await Bun.file(state).text()).cursors).toEqual({
			alpha: "alpha-3",
		});
	} finally {
		globalThis.fetch = originalFetch;
		console.log = originalLog;
		await rm(root, { recursive: true });
	}
});

test("a failed publisher keeps its cursor while other tools advance", async () => {
	const root = await mkdtemp(join(tmpdir(), "release-watch-test-"));
	const config = join(root, "watch.toml");
	const state = join(root, "cursors.json");
	await Bun.write(
		config,
		'[[tool]]\nid="ok"\nname="OK"\nkind="github"\nrepo="example/ok"\ntags=[]\n[[tool]]\nid="down"\nname="Down"\nkind="github"\nrepo="example/down"\ntags=[]',
	);
	await Bun.write(state, JSON.stringify({ cursors: { down: "down-1" } }));
	const originalFetch = globalThis.fetch;
	const originalLog = console.log;
	console.log = () => {};
	globalThis.fetch = (async (url: string | URL | Request) =>
		String(url).includes("/down/")
			? new Response("upstream unavailable", { status: 503 })
			: Response.json([
					{
						id: "ok-1",
						tag_name: "v1",
						name: "OK",
						body: "Notes",
						html_url: "https://example.test/ok",
						draft: false,
						prerelease: false,
					},
				])) as typeof fetch;
	try {
		expect(
			await run(["report", "--config", config, "--state", state, "--json"]),
		).toBe(1);
		expect(JSON.parse(await Bun.file(state).text()).cursors).toEqual({
			down: "down-1",
			ok: "ok-1",
		});
	} finally {
		globalThis.fetch = originalFetch;
		console.log = originalLog;
		await rm(root, { recursive: true });
	}
});
