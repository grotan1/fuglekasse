# Things to remember

Claude Code reads this file at the start of every session. It is public, so never put
passwords, addresses of cameras or personal details here. Add a rule when something has
been decided that the code does not show by itself, and keep each one short.

How the system works and why is in [FUGLEKASSE_PLAN.md](FUGLEKASSE_PLAN.md). How to use
it is in [README.md](README.md). Update both when something they describe changes.

## Design of the web page

The look is in [styles.css](fuglekasse_web/web/styles.css). Use what is there before
making something new.

- **Colors, text sizes and corners** come from the variables at the top of the style
  sheet. Do not write a new color, `font-size` or `border-radius` directly. Black,
  white and gray on top of pictures and video are the exception.
- **Green** is for what can be clicked or is chosen, and **red** only for errors,
  deleting, a camera that is off and the "live" label.
- **Cards** (`.panel`) hold forms, text and charts. Things side by side are both in
  cards, or neither is. The pictures in the gallery have no card around them.
- **Buttons:** one green for the main thing in a form or an empty list, `plain` for the
  rest, and `plain danger` for deleting. They are as wide as their text and are placed
  in a `.choices`, with saving first, then cancel, and deleting at the far right.
- **Everything that can be clicked reacts to the mouse.** Put this inside
  `@media (hover: hover)`, or it gets stuck after a tap on a phone.
- **Buttons and fields are equally high** (`--control`).
- **Fields** are made with the components in
  [field.dart](fuglekasse_web/lib/components/field.dart). Fields in forms have a darker
  border than choices outside them.
- **Drawings on buttons** are made with `IconButton` or `Drawing`, not with characters
  such as ‹ or ✕. A button with only a drawing needs a name for screen readers.
- **✕ closes, and a bin deletes.** The ✕ on the small pictures is the only exception.
- **Forms** are divided with `FormSection`. What only matters while a checkbox is on goes
  in its `details`.
- **Headings:** one `h1` on each page, and sizes that get smaller further in.
- **Deleting** always asks first, and says that it cannot be undone.
- **Nothing that can be empty first or last in a `.fragment`**, or Jaspr 0.23 does not
  remove it when the visitor goes to another page. Use a `div` instead.
- Look at every change in light and dark mode and at 375 pixels wide.

## Texts

- Everything visitors see is in `fuglekasse_web/lib/texts/`, in both Norwegian and
  English. The build fails if one is missing. Alerts by email have their own in
  `alert_texts.dart` on the server, and link previews in `link_preview_texts.dart`.
- Use short sentences and everyday words, in the texts, the documents and the comments.

## Settings

- The form of a camera is for how it films and senses movement. The form of a box is for
  everything that is saved and shown. **Settings** is only for what is common to all.
- When a setting moves, the migration must copy what was chosen before.

## Server

- Everything that shows a box, its pictures or its video goes through `BirdhouseAccess`.
- Files and video are fetched without the sign-in. Make their addresses with
  `picture_address.dart` and `hlsUrlFor`, so that they also work for private boxes.
- Everything only the admin may do is in `AdminEndpoint`.
- Pictures are deleted with `deletePictures` and clips with `deleteClips`, which also tell
  the pages that are open.
- What deletes old pictures or clips must leave those in the diary (`keptForDiary`).
- What the server asks `ffmpeg` to do must be in `tool/build_ffmpeg.sh` too, or it only
  works on your machine.
- After changing a `.spy.yaml` file, run `serverpod generate` in `fuglekasse_server`, and
  `serverpod create-migration` if a table changed. Never change a migration that has been
  pushed.
- The tests start with an empty database. Try a migration on a copy with data too.
- `postgres` stays below 3.9 until Serverpod works with it, and PostgreSQL stays at 17
  until there is a way to move the databases that are in use.
- Dart stays below 3.14 until there is a finished Jaspr that works with it.

## Before a commit

```bash
dart format fuglekasse_server/lib fuglekasse_server/test fuglekasse_web/lib
dart analyze
(cd fuglekasse_server && dart test)
tool/build_web.sh
```

- Daily work is on `dev`. `main` is only for releases, see "Release a new version" in the
  README.
- Commit and push only when asked to.
- The first line of a commit ends up on the release page, so write it for those who use
  Fuglekasse.
- Say so when an update changes the database, so that people take a backup first.
