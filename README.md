# Kad Jemputan Ayie & Iza

The card is a Flutter app in [flutter_app](flutter_app/README.md). This Next.js
site serves its web build, `public/ayie-iza`, at `/ayie-iza`. `/` redirects there.

## Run the site

```sh
npm install
npm run dev
```

This shows the last published build. To see changes while editing the card:

```sh
cd flutter_app
flutter run -d chrome
```

## Publish changes

```sh
sh flutter_app/tool/publish.sh
```

Then commit and push `public/ayie-iza`.
