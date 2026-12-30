# Kad Jemputan Ayie & Iza (Flutter)

The wedding card, served by the Next.js site in the parent folder. Runs on web,
Android and iOS.

## Run

```sh
flutter pub get
flutter run -d chrome
flutter test
```

## Build

```sh
flutter build web --release --no-web-resources-cdn
flutter build apk --release
```

`--no-web-resources-cdn` ships Flutter's engine with the site, so the card still
opens when Google's CDN is slow or blocked.

If `build/web` has no `manifest.json` after a build, run `flutter clean` and build
again: Flutter can drop files when the folder was opened as both `c:\` and `C:\`.

The web build is written to `build/web`. It includes a `vercel.json` that makes
`/responses` work when opened directly. To deploy that folder to Vercel:

```sh
vercel deploy build/web
```

## New customer

1. Change `lib/data/event_details.dart`.
2. Change the initials of `seal` in `tool/art/lib3d.js` and render the artwork.
3. Replace the couple's names in `web/index.html`, `web/manifest.json`,
   `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml` and
   `ios/Runner/Info.plist`, and the picture `web/images/thumbnail.jpg`.

## Where things are

| Path | Contents |
| --- | --- |
| `lib/data/event_details.dart` | Links, address, contacts, programme, dress code, music, RSVP backend |
| `lib/theme/app_theme.dart` | Colours, fonts, breakpoints |
| `lib/pages/` | The invitation (`/`) and the RSVP list (`/responses`) |
| `lib/widgets/sections/` | Sections of the card, including their text |
| `lib/widgets/artboard.dart` | Layout in design pixels (589 wide), scaled to the screen |
| `lib/widgets/sheets/` | Panels opened from the bottom bar |
| `lib/controllers/` | Auto-scroll tour and background music |
| `lib/services/` | RSVP, calendar and external links |
| `web/index.html` | Page title and social sharing preview |
| `assets/art/` | Artwork, rendered by `tool/art` |

## Artwork

The flowers, envelopes, curtains and ribbons are original 3D and vector artwork.
To change them, edit `tool/art/art.html` or `tool/art/lib3d.js`, then:

```sh
cd tool/art
npm install
node render.js
```

This needs Google Chrome.
