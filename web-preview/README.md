# TaskFlow - web preview

A framework-free rendering of **step 0 of TaskFlow**, served from the repository
so the desktop build and the web build can be compared side by side.

It is **not** a second application and it does not replace the Flutter project:
the real app lives in the repository root (`lib/`, `android/`, `windows/`).
This folder only re-implements the same pixels with plain HTML, CSS and JS,
because no Flutter for web toolchain is available in the environment that
produced it.

## Run it

```bash
cd web-preview
python3 -m http.server 8080
# then open http://localhost:8080
```

Any static file server works (`npx serve .`, `php -S localhost:8080`...).
Opening `index.html` directly from the filesystem also works: everything is
relative and there is no build step.

## What it contains

Everything step 0 of the Flutter app contains, with the same wording:

| Screen | URL (hash routing, like `GoRouter`) |
|---|---|
| Tasks / Inbox / Today / Next 7 Days / Completed | `#/tasks`, `#/inbox`, `#/today`, `#/next7-days`, `#/completed` |
| Calendar, Matrix, Focus, More, Profile | `#/calendar`, `#/matrix`, `#/focus`, `#/more`, `#/profile` |
| Settings > Appearance | `#/settings` |

- the responsive shell: bottom bar + drawer below 700 px, icon rail + sidebar
  from 700 px, plus the 340 px detail panel from 1000 px up;
- the "add task" button and its rounded bottom sheet;
- Settings: theme (light / dark / system), the 8 accent colours, the two
  densities, the four language choices, all persisted in `localStorage`;
- French, English and Arabic, with right-to-left layout for Arabic.

## Where the values come from

Nothing here is invented: the page reuses the tokens of the Flutter project.

| Here | In the Flutter project |
|---|---|
| the CSS custom properties of `styles.css` | `lib/core/theme/app_colors.dart` (`AppColors.light()` / `.dark()`, `accentPalette`) |
| `--sp-*`, `--r-*`, `--rail-width`... | `lib/core/theme/app_spacing.dart` (`AppSpacing`, `AppRadius`, `AppSizes`, `AppBreakpoints`) |
| the `STRINGS` table of `app.js` | `lib/l10n/app_en.arb`, `app_fr.arb`, `app_ar.arb` (same 53 keys) |
| the routes | `lib/app/router.dart` (`AppRoutes`) |
| the five destinations | `lib/features/shell/presentation/widgets/shell_destination.dart` |
| the settings and their defaults | `lib/core/settings/app_settings.dart` |

**When a token changes in the app, change it here too.** The two are meant to
stay identical; the web page is the fast way to check a colour or a spacing
without rebuilding the Windows or Android app.

## Differences that are deliberate

- **Fonts**: the page ships Roboto and the Material icon font in `fonts/`
  (subset `woff2`, from `@fontsource`), so it renders offline. Flutter bundles
  the same two fonts.
- **Text scale**: Flutter applies the platform text scale; the page uses the
  browser zoom. `AppSettings.textScale` is not exposed by any screen in step 0
  on either side.
- **Platform chrome**: the Flutter window has an OS title bar; the page has the
  browser. Everything inside is identical.
