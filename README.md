# Open-HeadOn

An open-source modern revival of **HEAD-ON**, the classic 2-player 2D gravity shooter created in 1999–2001 by **Bjørn Bæverfjord** and **Øyvind Mørk** ([Headstrong Software](http://sciencezero.org/headon)).

---

## 🎯 Mission

The goal of this project is to faithfully preserve and modernize **HEAD-ON** for contemporary platforms (macOS, Windows, Linux, and Web) using **Godot 4**.

- **100% Gameplay Fidelity:** Preserve the exact original physics (gravity, inertia, rotation angles, bounce restitution, docking).
- **Faithful Aesthetics:** Pixel-perfect 8-bit palette graphics and original sound effects.
- **Modern Hardware Support:** Cross-platform gamepad support, modern aspect ratios, fullscreen scaling, and local split-screen / multi-monitor play.
- **Respect & Attribution:** Full original credits remain with Headstrong Software.

---

## 🕹️ About the Original Game

* **Title:** HEAD-ON
* **Developers:** Bjørn Bæverfjord & Øyvind Mørk (Headstrong Software)
* **Release:** 1999–2003 (Retail 1.1a)
* **Genre:** 2D Gravity Shooter (1 or 2 players)
* **Modes:** 
  - **WAR!**: 2-player aerial dogfights with dynamic catch-up balancing.
  - **GET!**: Race to capture stars within a 99-second countdown.

---

## 🛠️ Tech Stack

* **Engine:** [Godot 4](https://godotengine.org/)
* **Languages:** GDScript / C#
* **Target Platforms:** macOS (Apple Silicon / Intel), Windows, Linux, Web (WASM)

---

## 🌐 Browser build

The project exports for the web with the `Web` preset in `export_presets.cfg`
(threads enabled, because level 09's custom-seed generation runs in a `Thread`):

```sh
# export templates for 4.7.2 in ~/Library/Application Support/Godot/export_templates
godot --headless --path . --export-release Web build/web/index.html

# serve it: Godot's threaded web build needs cross-origin isolation
python3 -I tools/serve_web.py --port 8060 --root build/web
# then open http://127.0.0.1:8060
```

`tools/serve_web.py` sends `Cross-Origin-Opener-Policy` /
`Cross-Origin-Embedder-Policy`; a plain `python3 -m http.server` does not, and
the engine stops with a cross-origin isolation error. Use `--export-debug` for
a build that prints the engine log to the browser console (`F12`).

---

## 📜 Credits & Disclaimer

* Original design, code, graphics, and concept © 1999–2003 **Headstrong Software** (Bjørn Bæverfjord & Øyvind Mørk).
* This project is a non-commercial community revival dedicated to software preservation and gaming history.
