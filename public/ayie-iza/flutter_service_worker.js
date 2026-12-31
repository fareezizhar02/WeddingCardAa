'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"assets/AssetManifest.bin": "273b982a2600ec19ac25bef8d7b72f91",
"assets/AssetManifest.bin.json": "400a1d352bd29b04726dda6a94e2b7f0",
"assets/AssetManifest.json": "49687fc2b8e0240a1e6ade700832eae2",
"assets/assets/art/cover.webp": "e2ed35e349edd70b6a7098eea10f53a4",
"assets/assets/art/cover_back.webp": "26a0c433b664ae2cb1687bbd94423112",
"assets/assets/art/cover_butterflies.webp": "2c1b9ac690ce0ebe2520842cf32e8d70",
"assets/assets/art/cover_flowers.webp": "d7451fdd2a425719b130a9f1d3ca5640",
"assets/assets/art/curtain.webp": "eb89ae260356f715dad7b65cd70589e2",
"assets/assets/art/frame.webp": "a0c57bcf3bfb85cc0972739ee59b2bfe",
"assets/assets/art/frame_flower.webp": "090ce3aae2af1857b03d6d19f7dd5b4e",
"assets/assets/art/icon_arch.webp": "b6bf09d3e9ea6abe4c79e31355ba6f6e",
"assets/assets/art/icon_car.webp": "2756a956dfab9690afbece6d3cdcc213",
"assets/assets/art/icon_map.webp": "9e284444efa50fcb7daee26c38de276e",
"assets/assets/art/letter.webp": "a4ce0b5a859b20764f1f0201ac696fee",
"assets/assets/art/letter_butterflies.webp": "04abcc0563026eb229bdd8e59d668a66",
"assets/assets/art/letter_sprigs.webp": "d1aa1f4e1474137ce30714bfe16d4fc3",
"assets/assets/art/opening_back.webp": "db08063521ba312061222a1a90efc29c",
"assets/assets/art/opening_flap.webp": "fc957f976f89589cd0b2a274f72a8207",
"assets/assets/art/opening_flowers.webp": "c10f0f553a5404c25cd086631e96a6ff",
"assets/assets/art/opening_lining.webp": "f22177a47baea073030089ad7386b054",
"assets/assets/art/opening_pocket.webp": "8c97494998f75bcc078ceb497d1b39c3",
"assets/assets/art/petal_cream.webp": "a732a195e45155f877176496ad68ba19",
"assets/assets/art/petal_maroon.webp": "882487fab4dfa75f2b28be27de1ae587",
"assets/assets/art/plaque.webp": "e1c5d151d80964abe77275ceebb8860a",
"assets/assets/art/plaque_flowers.webp": "90895b482a836bd14dd9bb08d1250d48",
"assets/assets/art/seal.webp": "c9216ed27af2b200550ce0579371e281",
"assets/assets/art/vinyl.webp": "27f83f3c552b0cb6c5b5b4caca9896b3",
"assets/assets/fonts/Allura-Regular.ttf": "c6f8bf4a8d9d0e0d981d0be4ae2d2d79",
"assets/assets/fonts/Amiri-Regular.ttf": "ec11e84334894cf790512622f57e3190",
"assets/assets/fonts/Eczar.ttf": "2d26d338d36619e60fc98e285c3624d2",
"assets/assets/fonts/OpenSans.ttf": "591d60b5878e7b8b62f7ea553dbdf8c2",
"assets/assets/fonts/PlayfairDisplay-Italic.ttf": "a94bf8e2798ad379919855c03694568d",
"assets/assets/fonts/PlayfairDisplay.ttf": "038aec929d8d05c5de0bb20e040f9973",
"assets/assets/fonts/Tinos-Regular.ttf": "74080921eb14e1cf6d013f9be347b300",
"assets/assets/fonts/ViaodaLibre-Regular.ttf": "d52e43e7ff09bc90b6e4793a373b3ae1",
"assets/assets/images/GMaps.png": "175c1e1664bf54a290ca9eefdbba54d6",
"assets/assets/images/lagu.jpg": "868dc53bf7983aaa28546a02e7d00cda",
"assets/assets/images/Waze.png": "d5e94db92d88508d42d50a2876f64adf",
"assets/assets/music/sinar-cinta.mp3": "a2de917e9d94016304f0e20e14a4e6f8",
"assets/FontManifest.json": "0b5cda7ba80c157e41d5d06fca0b61af",
"assets/fonts/MaterialIcons-Regular.otf": "135b794eaa112c11ef6deab6f30f28af",
"assets/NOTICES": "722ebfbd5d8747849bfe5fca3a5faa60",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w100.ttf": "42495f76f814ab1c76ac7eb2e149afe6",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w200.ttf": "24a45400591f7901275a083ea7db840d",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf": "ef74e4c492e6fd45b28800d758c0bc2a",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w400.ttf": "633fccedf9ad6b62f107cd68f54e7774",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w500.ttf": "ec4f5028aec63b457b155c2ea6a012b4",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w600.ttf": "e11e5059c6b369aec3361ce00023db97",
"assets/packages/lucide_icons_flutter/assets/lucide.ttf": "21d07273269f618f5c792c0d15e0382b",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
"canvaskit/canvaskit.js.symbols": "bdcd3835edf8586b6d6edfce8749fb77",
"canvaskit/canvaskit.wasm": "7a3f4ae7d65fc1de6a6e7ddd3224bc93",
"canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
"canvaskit/chromium/canvaskit.js.symbols": "b61b5f4673c9698029fa0a746a9ad581",
"canvaskit/chromium/canvaskit.wasm": "f504de372e31c8031018a9ec0a9ef5f0",
"canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
"canvaskit/skwasm.js.symbols": "e72c79950c8a8483d826a7f0560573a1",
"canvaskit/skwasm.wasm": "39dd80367a4e71582d234948adc521c0",
"favicon.png": "5dcef449791fa27946b3d35ad8803796",
"flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
"flutter_bootstrap.js": "bab405b44134bade7aa87ebe52f00940",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"images/thumbnail.jpg": "ad4307cd11e199db3e6d878eb425e4de",
"index.html": "f8a170e5f1d5911be7a09e032998d257",
"/": "f8a170e5f1d5911be7a09e032998d257",
"main.dart.js": "839917dced9113d3d337ac796b3aad95",
"manifest.json": "0962df0373a1cfeb479d4bbd9bc760e4",
"vercel.json": "3ce034f37a6661efc8073a99b87d2c87",
"version.json": "fa62a0f385fd246e09c15612da75b2b8"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
