# Wall FX

![Wall FX: live web scenes as your Omarchy wallpaper](preview.png)

Use three.js and other local web scenes as your [Omarchy](https://omarchy.org) wallpaper. Scenes draw behind your windows, are click-through, and stop while every monitor shows a fullscreen window.

Wall FX was previously called Webwall. The plugin ID, commands and settings paths still use `webwall`.

## Scenes

Six scenes are included: Bubbles, Particle waves, Colour curves, Linked points, Foggy terrain and Shader swirl.

![The six bundled scenes playing](docs/screens/scenes.gif)

Bubbles on an Omarchy desktop:

![The Bubbles scene behind the Omarchy bar](docs/screens/desktop.png)

## Install

```bash
omarchy plugin add https://github.com/neshath/omarchy-wallfx.git --enable
```

Remove with `omarchy plugin remove io.github.neshath.webwall`.

Requires `qt6-webengine` and `layer-shell-qt`.

## Your own scenes

Put `.html` files (games, shaders, loops) in `~/.config/omarchy/webwall/` and pick them from the bar panel.

<img src="docs/screens/panel.png" alt="The Wall FX bar panel" width="332">

- **Play mode** sends mouse and keyboard to the page. Show an empty workspace, click the desktop and play. Turn it off from the bar panel.
- **Sound** is off by default.
- **Internet** is off by default and switches off again when you change pages.
- Page storage (`localStorage`, IndexedDB) is kept between runs.

To use the bundled three.js, add this import map:

```html
<script type="importmap">{"imports":{
  "three": "../plugins/io.github.neshath.webwall/web/build/three.module.js",
  "three/addons/": "../plugins/io.github.neshath.webwall/web/examples/jsm/"
}}</script>
```

**Only add pages you trust.** A scene can read local files, because ES modules need file access.

## Controls

`omarchy-shell webwall toggle|next|play|sound|online|reload|setPage <name-or-absolute-path>|status`. Settings: `~/.config/omarchy/webwall.json`.

Optional keybind to leave play mode, in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER ALT", "P", hl.dsp.exec_cmd("omarchy-shell webwall play"))
```

## Credits

three.js and its examples are MIT licensed, see `web/LICENSE.three.js`. The bubbles scene is original to this project. MIT licence.
