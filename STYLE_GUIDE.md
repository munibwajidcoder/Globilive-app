Project style guide (auto-generated summary)

Goal
- Keep a consistent UI style across the codebase. This guide records the conventions I learned from the repo so the assistant can make suggestions that match your code.

Where themes & colors live
- Global ColorScheme: `lib/core/theme/colorscheme.dart` (named `colorSchemeLight`).
- App-wide colors: `lib/core/constants/app_colors.dart` (use for brand/static colors).
- Theme helpers: `lib/core/constants/constants.dart`
  - `colorScheme(context)` -> `Theme.of(context).colorScheme`
  - `textTheme(context)` -> `Theme.of(context).textTheme`

Typography
- Use `textTheme(context)` or `appTextTheme` (defined in `lib/core/theme/text_theme.dart`) which uses GoogleFonts.dmSans.
- Prefer `textTheme(context).<slot>?.copyWith(...)` for local tweaks rather than hardcoding fonts.

Colors
- Prefer `colorScheme(context).<slot>` for surface/contrast/primary/secondary usage.
- Use `AppColors.*` for brand-specific colors (e.g., `AppColors.tagBlue`).

Widgets & patterns
- Reuse shared widgets: `CustomElevatedButton`, `GlassContainer`, etc.
- Feature structure: `lib/features/<feature>/{view,model,widgets}`.
- Models live in `model/`; small widgets in `widgets/` or `lib/widgets` when shared.

Modal & sheets
- Use `colorScheme(context).surface` as modal background and rounded top `BorderRadius.vertical(top: Radius.circular(20))`.

Buttons
- Prefer `CustomElevatedButton` for consistent radii/padding/colors.

Image
- Use `CachedNetworkImage` with `imageBuilder` when custom shapes are required (e.g., circular avatars).

How the assistant will use this
- When suggesting changes, I will prefer `colorScheme(context)` + `textTheme(context)` and `AppColors` for accents.
- I will avoid suggesting hardcoded fonts or Colors.* unless for quick prototyping or when AppColors doesn't fit.

Common code examples
- Text: `Text('Title', style: textTheme(context).headlineSmall?.copyWith(color: colorScheme(context).surface))`
- Button: `CustomElevatedButton(backgroundColor: colorScheme(context).secondary, textColor: colorScheme(context).surface, text: 'Apply', onPressed: () {})`
- Circular network image: use `CachedNetworkImage(imageUrl: url, imageBuilder: (c, img) => Container(decoration: BoxDecoration(shape: BoxShape.circle, image: DecorationImage(image: img, fit: BoxFit.cover))))`

If you want
- I can run an automated scan and produce a short report of files that currently deviate (hardcoded Colors.* or fontFamily usage).
- I can add a lint script or a CI check to highlight deviations automatically.

Instructions for the assistant
- "Use the project style" means: prefer `colorScheme(context)`, `textTheme(context)`, `AppColors` for colors, `CustomElevatedButton` for primary buttons, and `dmSans` for fonts.

Last updated: (assistant)
