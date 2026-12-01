// The Edit button in the preview header of my-files: opens the shown file in
// micro, in a split below the focused pane. common/herdr.sh splices the call into the
// header of the shipped Files panel and copies micro.js from open-in-micro.
import { h_flex } from "gpui-base";
import { notify } from "herdr";
import { openInMicro } from "./micro.js";

async function edit(root, file) {
  try {
    await openInMicro({ file, folder: root });
  } catch (error) {
    notify({ title: "Could not open micro", body: `${error}`, level: "error" });
  }
}

export function editButton(root, file, t) {
  return h_flex().id("files-edit").h(24).px(8).flex_none().items_center().rounded(6)
    .text_size(12).bg(t.chrome).text_color(t.muted).cursor_pointer()
    .hover(s => s.bg(t.hover))
    .on_click(() => edit(root, file))
    .child("Edit");
}
