# Mobile branding assets

Generate these from the master SVGs in `../../docs/branding/` (see that folder's README):

- `icon-1024.png` — 1024×1024 app icon (from `logo-vendra-mark.svg`)
- `icon-foreground.png` — transparent foreground for the adaptive Android icon + splash

Then run:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
