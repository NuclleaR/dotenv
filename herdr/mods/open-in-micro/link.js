// Ctrl+click on a file path in a terminal opens it in micro, in a split to the
// right of the clicked terminal. Only text files: a local binary file is passed
// on to Herdr's usual opener, a remote one is refused inside the new split.
import { exec, notify, run } from "herdr";

// Runs in the new split, on the terminal's machine: micro may be missing there,
// and a remote file could not be checked before the split was opened.
const OPEN = [
  'command -v micro >/dev/null || { echo "micro is not installed on this machine"; read -r _; exit 1; }',
  // The file is the last argument: a +line:column one may come before it
  'for f; do :; done',
  'if [ -s "$f" ] && ! grep -Iq . "$f"; then echo "$f is not a text file"; read -r _; exit 1; fi',
  'exec micro "$@"',
].join("\n");

// A plain text file, or an empty one. Directories and binaries are not for micro.
const IS_TEXT = '[ -f "$1" ] && { [ ! -s "$1" ] || grep -Iq . "$1"; }';

// Herdr gives no resolved path for a remote terminal, only the text that was
// clicked, which may still carry the :line:column suffix it parsed.
function remotePath(link) {
  if (link.raw.startsWith("file:")) return null;
  if (link.line === undefined) return link.raw;
  return link.raw.replace(/(:\d+(-\d+)?(:\d+)?|#L\d+(-L?\d+)?)$/, "");
}

export async function handleLink(click) {
  const { link, source } = click;
  if (link.kind !== "file") return "pass";

  let file = link.path;
  if (file) {
    const check = await exec("sh", ["-c", IS_TEXT, "sh", file]);
    if (check.code !== 0) return "pass";
  } else if (source.machine) {
    file = remotePath(link);
  }
  if (!file) return "pass";

  const args = link.line ? [`+${link.line}:${link.column ?? 1}`, file] : [file];
  try {
    await run("terminal.open", {
      argv: ["sh", "-c", OPEN, "micro", ...args],
      folder: source.cwd ?? undefined,
      place: "right",
      name: `micro ${file.split("/").pop()}`,
    });
    return "handled";
  } catch (error) {
    notify({ title: "Could not open micro", body: `${error}`, level: "error" });
    return "pass";
  }
}
