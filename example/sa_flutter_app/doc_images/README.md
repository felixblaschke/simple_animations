# Images of the documentation

The GIFs and graphics in `doc/images` are not recorded by hand. A script renders real Flutter widgets, so an image always shows what the code really does.

## Add an image

1. **Pick what to show.** One image explains one idea. If possible, show the widget from the code example next to it (`lib/doc/<chapter>/`). Build a scene only if the idea needs more, like labels or a comparison.
2. **Build the scene**, if you need one, in `<chapter>_scenes.dart`. `scene_kit.dart` has the building blocks: `Clock`, `Label`, `box`, `PairScene` and `Lane`. Take colors from `lib/brand.dart`.
3. **Register it** in `render.dart` with `capture('<chapter>_<idea>', ...)`. The name becomes the file name.
4. **Render it** from the root of the repository. This needs `ffmpeg`:

   ```bash
   dart run tool/update_doc_images.dart <name>
   ```

   Without a name, it renders all images.
5. **Look at the result.** Check single frames from the beginning, the middle and the end. Extract one, for example the one at 1.5 seconds:

   ```bash
   ffmpeg -ss 1.5 -i doc/images/<name>.gif -frames:v 1 frame.png
   ```

6. **Embed it** in the Markdown file, with a text that describes what happens:
   - In `doc/`: `![Five squares pop up one after another](images/natural_delay.gif)`
   - In the main `README.md`: an `<img>` tag with a `width` and the full GitHub URL, like the images that are already there. pub.dev shows this file too, but the images are not part of the package.

## Settings of `capture`

- `size`: 640 × 260 by default. Reduce the height if there is empty space.
- `length`: leave it out for a still image. The result is a PNG then.
- `skip`: leaves out the beginning.
- `script`: lets a mouse cursor use the widgets. See below.

The GIF repeats forever. Choose a `length` that shows the result for about a second before it starts over.

## Show an interaction

Pass a list of `CursorStep` as `script`. Each step says when (`at`, in seconds) the cursor arrives at a `target`, and whether the button is `pressed` from then on. A `caption` explains the step at the top of the image. Leave space for it.

- Click: one step with `pressed: true` and another one 0.2 seconds later without it.
- Drag: several steps with `pressed: true` and different targets.

The events are real: buttons, sliders and gestures react as they do in an app. `developer_tools_scripts.dart` has examples for both.

## Good to know

- **The clock is simulated.** The result does not depend on the speed of the computer, and rendering twice creates the same file. Code that reads the real time does not work here. That affects the `fps` parameter, so `FrameRateScene` imitates it.
- **An image can have up to 1 MB.** The script fails if it is larger, because Git keeps every version forever. Reduce the `length` or the `size`, or move fewer things at once.
- **A GIF has 25 frames per second and 96 colors.** Prefer plain areas. Gradients get visible steps.
- **Text shows up as boxes** if its font is not loaded. Set `fontFamily: 'Roboto'` if a text has no `Material` widget above it.
