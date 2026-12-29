// Run after Quarto renders. All paths below are relative to the project root.
const out = Deno.env.get("QUARTO_PROJECT_OUTPUT_DIR") || "docs";
const origin = "https://harutoito.com";
const sitemap = out + "/sitemap.xml";
const decoder = new TextDecoder();

function git(...args: string[]) {
  try {
    const result = new Deno.Command("git", { args, stderr: "null" }).outputSync();
    return result.success ? decoder.decode(result.stdout).trim() : "";
  } catch {
    return "";
  }
}

const history = git("rev-parse", "--is-shallow-repository") === "false";
function modified(file: string) {
  if (!history) return "";
  const source = file.replace(/\.html$/, ".qmd");
  const paths = [source];
  if (file === "blog/index.html") paths.push("posts");
  if (file === "notes/index.html") paths.push("assets/notes");
  if (file === "index.html" || file === "ja/index.html") {
    paths.push("data/wip.yml", "data/presentations.yml", "_templates");
  }
  if (file.startsWith("posts/") && file.endsWith("/index.html")) {
    paths.push(file.slice(0, -"index.html".length));
  }
  if (!git("ls-files", "--", source)) return "";
  return git("log", "-1", "--format=%cI", "--", ...paths);
}

// Preserve the original relative path, query, and fragment. Leave external links alone.
function links(html: string) {
  return html.replace(/<a\b[^>]*>/gi, tag =>
    tag.replace(/(\shref=["'])([^"']+)(["'])/i, (all, start, href, end) => {
      if (/^(?:[a-z][\w+.-]*:|\/\/)/i.test(href) && !href.startsWith(origin + "/")) return all;
      const path = href.split(/[?#]/, 1)[0];
      if (!/(^|\/)index\.html$/.test(path)) return all;
      return start + (path.slice(0, -10) || "./") + href.slice(path.length) + end;
    })
  );
}

let xml = "";
try {
  xml = await Deno.readTextFile(sitemap);
} catch (error) {
  if (!(error instanceof Deno.errors.NotFound)) throw error;
}
if (xml) {
  const fixed = xml.replace(/<url>[^]*?<\/url>/g, block => {
    const loc = block.match(/<loc>([^<]+)<\/loc>/)?.[1];
    if (!loc || !loc.startsWith(origin + "/")) return block;
    const url = loc.replace(/\/index\.html$/, "/");
    const file = decodeURIComponent(new URL(url).pathname.slice(1)) +
      (url.endsWith("/") ? "index.html" : "");
    if (!file.endsWith(".html") || file.split("/").includes("..")) return block;
    const target = out + "/" + file;
    const html = Deno.readTextFileSync(target);
    const updated = links(html);
    if (updated !== html) Deno.writeTextFileSync(target, updated);
    const date = modified(file);
    return block.replace(/\s*<lastmod>[^<]*<\/lastmod>/g, "")
      .replace("<loc>" + loc + "</loc>", "<loc>" + url + "</loc>" +
        (date ? "\n    <lastmod>" + date + "</lastmod>" : ""));
  });
  await Deno.writeTextFile(sitemap, fixed);
}
