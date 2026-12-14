// A pane's header, for layouts that frame their panes:
//   { "tab": "active", "pane": { "header": { "content": { "mod": "pane-josep" } } } }
// Shows the program's icon (the app's program table), the agent's name or
// the terminal's title, the folder, and the agent's status; buttons split, zoom and close
// this pane. Props from the app: { pane, terminal }. Click: focus the pane.

import { View, div, svg, image } from "gpui-kit";
import { h_flex } from "gpui-base";
import { panes, props, run, theme, home, layout } from "herdr";

// Match the first visible tab frame, including the active child of a stack.
function paneFrame(node) {
  if (!node || node.hidden) return null;
  if (node.content?.tab && node.content.pane) return node.content.pane;
  let children = node.children ?? [];
  if (node.type === "stack") {
    const visible = children.filter(child => !child.hidden);
    children = [visible.find(child => child.id === node.active) ?? visible[0]];
  }
  for (const child of children) {
    const frame = paneFrame(child);
    if (frame) return frame;
  }
  return null;
}

function icon(p, size, color) {
  if (!p?.icon) return null;
  return p.tint ? svg(p.icon).size(size).flex_none().text_color(color) : image(p.icon).w(size).h(size).flex_none();
}

const MAX_SEGMENTS = 4;

// Splits a pane's folder into breadcrumb segments, with "~" for the home
// folder. Handles Windows separators and drive letters, and remote Unix homes
// (/home/<user>, /root), where home() (this computer's) does not apply.
function pathParts(cwd, remote) {
  if (!cwd) return [];
  const norm = cwd.replace(/\\/g, "/").replace(/(.)\/+$/, "$1");
  let rest = norm;
  let first = null;
  const h = (home() || "").replace(/\\/g, "/").replace(/\/+$/, "");
  const unixHome = norm.match(/^(\/home\/[^/]+|\/root)(\/.*)?$/);
  if (!remote && h && norm.toLowerCase() === h.toLowerCase()) return ["~"];
  if (!remote && h && norm.toLowerCase().startsWith(h.toLowerCase() + "/")) {
    first = "~";
    rest = norm.slice(h.length);
  } else if (unixHome) {
    first = "~";
    rest = unixHome[2] ?? "";
  } else if (/^[A-Za-z]:/.test(norm)) {
    first = norm.slice(0, 2).toUpperCase();
    rest = norm.slice(2);
  } else if (norm.startsWith("/")) {
    first = "/";
  }
  const parts = [first, ...rest.split("/").filter(Boolean)].filter(Boolean);
  // Long paths keep the root and the last folders: "~ › … › repo › src".
  return parts.length > MAX_SEGMENTS ? [parts[0], "…", ...parts.slice(-(MAX_SEGMENTS - 2))] : parts;
}

function chevron(t) {
  return svg("mods/pane-josep/chevron-right.svg").size(10).flex_none().text_color(t.dim);
}

// Folder icon, then the path as segments; the last one (where you are) stands out.
function breadcrumb(t, pane, cwd, remote) {
  const parts = pathParts(cwd, remote);
  if (!parts.length) return null;
  const items = [];
  parts.forEach((part, i) => {
    if (i > 0) items.push(chevron(t));
    const last = i === parts.length - 1;
    items.push(div().flex_none().when(last, (el) => el.flex_shrink(1).min_w(0).truncate())
      .text_color(last ? t.foreground : t.muted).when(last, (el) => el.font_medium()).child(part));
  });
  return h_flex().id(`ph-path-${pane}`).flex_shrink(1).min_w(0).gap(4).items_center().overflow_hidden()
    .tooltip(cwd)
    .child(svg("mods/pane-josep/folder.svg").size(13).flex_none().text_color(t.accent))
    .children(items);
}

function branchChip(t, branch) {
  if (!branch) return null;
  return h_flex().flex_none().gap(4).items_center().px(6).h(18).rounded(5).bg(t.raised).text_color(t.muted)
    .child(svg("mods/pane-josep/git-branch.svg").size(11).flex_none().text_color(t.ansi5))
    .child(div().max_w(180).truncate().child(branch));
}

function machineChip(t, machine) {
  if (!machine) return null;
  return h_flex().flex_none().gap(4).items_center().text_color(t.muted)
    .child(svg("mods/pane-josep/server.svg").size(11).flex_none().text_color(t.ansi6))
    .child(machine);
}

export default class Pane extends View {
  init() { this.hovered = false; }

  me() {
    return panes().find((p) => p.pane === props()?.pane);
  }

  button(t, id, icon, command, args) {
    return div()
      .id(id)
      .p(3)
      .rounded(4)
      .text_color(t.dim)
      .hover((s) => s.bg(t.hover).text_color(t.foreground))
      .on_click((_e, cx) => {
        cx.stop_propagation();
        run(command, args);
      })
      .child(svg(`mods/pane-josep/${icon}.svg`).size(14));
  }

  render(cx) {
    const t = theme();
    const p = this.me();
    if (!p) return div();
    const name = p.name || ((p.program?.agent || p.program?.shell) && p.program.name) || p.title || p.program?.name || "shell";
    const pic = icon(p.program, 14, t.dim);
    const st = p.status;
    const pane = p.pane;
    const bottom = paneFrame(layout())?.header?.position === "bottom";
    // Remote terminal addresses carry their machine: "wsl/t3".
    const machine = p.terminal?.includes("/") ? p.terminal.split("/")[0] : null;
    const crumbs = breadcrumb(t, pane, p.cwd, machine);
    const branch = branchChip(t, p.branch);
    const remote = machineChip(t, machine);
    return h_flex()
      .id(`pane-head-${pane}`)
      .size_full()
      .px(10)
      .gap(8)
      .items_center()
      // No own background: the pane frame's translucent, rounded background
      // shows through, so the header's square corners no longer poke out.
      .when(bottom, el => el.border_t(1))
      .when(!bottom, el => el.border_b(1))
      .border_color(t.border)
      .text_size(12)
      .on_hover((hovered, cx) => { this.hovered = hovered; cx.notify(); })
      .on_click(() => run("pane.focus", { pane }))
      .when(Boolean(pic), (el) => el.child(pic))
      .child(div().flex_none().truncate().max_w(220).font_medium().text_color(t.foreground).child(name))
      .when(Boolean(crumbs || remote), (el) => el.child(div().flex_none().w(1).h(14).bg(t.border)))
      .when(Boolean(remote), (el) => el.child(remote))
      .when(Boolean(crumbs), (el) => el.child(crumbs))
      .when(Boolean(branch), (el) => el.child(branch))
      .child(div().flex_1())
      .when(st === "working", el => el.child(svg("mods/workspace-chrome/spinner.svg").size(12).flex_none().text_color(t.working).spin(900)))
      .when(st === "blocked", el => el.child(div().flex_none().px(6).h(18).flex().items_center().rounded(5).bg(t.blocked + "26").text_size(10.5).font_semibold().text_color(t.blocked).child("Needs you")))
      .when(st === "done", el => el.child(div().size(7).flex_none().rounded(4).bg(t.done)))
      .when(this.hovered, el => el
        .child(this.button(t, `ph-r-${pane}`, "split-right", "pane.split", { direction: "right", pane }))
        .child(this.button(t, `ph-d-${pane}`, "split-down", "pane.split", { direction: "down", pane }))
        .child(this.button(t, `ph-z-${pane}`, p.zoomed ? "unzoom" : "zoom", "pane.zoom", { pane }))
        .child(this.button(t, `ph-x-${pane}`, "close", "pane.close", { pane })));
  }
}
