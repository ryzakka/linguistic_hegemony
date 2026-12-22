'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"favicon.png": "9385f379fd95c0f2ceef5ef5889aab53",
"main.dart.js": "9376ce7cd0b998577d37042bce827f5e",
"flutter.js": "24bc71911b75b5f8135c949e27a2984e",
"flutter_bootstrap.js": "3dcf12f7f8bddbb6daa5093b61cc116c",
"manifest.json": "44413f7c729b2aa62f328d7f8f971006",
"compass.svg": "32e9952a926e602c9297c68cc6b72958",
"index.html": "b9e7c9026a4e291b30e1b976c3537ece",
"/": "b9e7c9026a4e291b30e1b976c3537ece",
"version.json": "df130932cec5ae8417ba90802d9b4abb",
"canvaskit/skwasm.wasm": "7e5f3afdd3b0747a1fd4517cea239898",
"canvaskit/skwasm_heavy.wasm": "b0be7910760d205ea4e011458df6ee01",
"canvaskit/canvaskit.js.symbols": "a3c9f77715b642d0437d9c275caba91e",
"canvaskit/skwasm.js.symbols": "3a4aadf4e8141f284bd524976b1d6bdc",
"canvaskit/canvaskit.js": "8331fe38e66b3a898c4f37648aaf7ee2",
"canvaskit/canvaskit.wasm": "9b6a7830bf26959b200594729d73538e",
"canvaskit/skwasm_heavy.js.symbols": "0755b4fb399918388d71b59ad390b055",
"canvaskit/skwasm_heavy.js": "740d43a6b8240ef9e23eed8c48840da4",
"canvaskit/skwasm.js": "8060d46e9a4901ca9991edd3a26be4f0",
"canvaskit/chromium/canvaskit.js.symbols": "e2d09f0e434bc118bf67dae526737d07",
"canvaskit/chromium/canvaskit.js": "a80c765aaa8af8645c9fb1aae53f9abf",
"canvaskit/chromium/canvaskit.wasm": "a726e3f75a84fcdf495a15817c63a35d",
"icons/Icon-512.png": "b0953f0560b0facc54418f6ef6ba2d10",
"icons/Icon-maskable-192.png": "236fa3445a775109f6bcef5c7f39a7bc",
"icons/Icon-192.png": "236fa3445a775109f6bcef5c7f39a7bc",
"icons/Icon-maskable-512.png": "b0953f0560b0facc54418f6ef6ba2d10",
"assets/fonts/MaterialIcons-Regular.otf": "dbf1da1049bc12c051e90e1d63b88a5b",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/shaders/stretch_effect.frag": "40d68efbbf360632f614c731219e95f0",
"assets/FontManifest.json": "51b37fa4f308c9ef20fbb4147dcac0ad",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/AssetManifest.bin.json": "7e820ec42eb7c294b1c4a011d10f1d88",
"assets/NOTICES": "09cc7528c5b9cc2e2eb2a6aef86c68fd",
"assets/assets/atlas/powers.webp": "1a6f5739ac2f141710b9fbbf54ce984b",
"assets/assets/atlas/intrigue.webp": "7d88e45d2752011d05b4eb183eab7f6c",
"assets/assets/atlas/leaders_east.webp": "4f3d29b8359f76e3c679eb00c9fc9ac9",
"assets/assets/atlas/miniatures.webp": "9d609d70bcf3f64f1c0b29d2fd515b5d",
"assets/assets/atlas/leaders.webp": "2f77b5e5c23863f4e4dabf04d87ecba1",
"assets/assets/atlas/instruments.webp": "0ab5aa0d7e6e8749c3f4674ca8f40725",
"assets/assets/atlas/study.webp": "26027ac2eaed90bcfb19fa874863a43a",
"assets/assets/atlas/factions.webp": "4d6cb76510c1ff655fac6f8bec1149a6",
"assets/assets/atlas/cartographer.webp": "0ea5abf17e8a9a53fb6baa8b4932fb2e",
"assets/assets/atlas/generations.webp": "c923fcfb4dec585000623ed70cddaf5d",
"assets/assets/atlas/chambers.webp": "f3365003f28f0d2d6b4d10fa72f9980d",
"assets/assets/atlas/academy.webp": "6fe6f37589009d9138842e2dff422633",
"assets/assets/atlas/hall.webp": "f5163469e6ba5385e4fca79188ea590e",
"assets/assets/atlas/landmarks.webp": "8a2654f2c7cc703f003525df639e95dc",
"assets/assets/atlas/terrain.webp": "0012cb171458744a5fc72cadc7651a47",
"assets/assets/atlas/politics.webp": "acf6a76abc23b173421d562b804a8163",
"assets/assets/atlas/portraits.webp": "6c14f0b35c56f69d03a1ff034ce5a71e",
"assets/assets/type/AtlasHan.ttf": "b623fe18126efae8604a92a67f113687",
"assets/assets/type/SourceSans3-LICENSE.txt": "b80846b87d2b15e26e95885e0a3d5fe7",
"assets/assets/type/AtlasSymbols.ttf": "8ab0064149d2d350e4119fbfca1f8b1f",
"assets/assets/type/NotoSansJP-LICENSE.txt": "d2465e789a13c74a8ec3ce4df0c43447",
"assets/assets/type/DejaVuSans-LICENSE.txt": "2f0635d43edecbfd3e0e88b62b05f073",
"assets/assets/type/Cinzel.ttf": "1508f55ab758848d97d365c9c7c89bb9",
"assets/assets/type/Roboto-LICENSE.txt": "3b83ef96387f14655fc854ddc3c6bd57",
"assets/assets/type/Cinzel-LICENSE.txt": "6aa143810354691fd0bf485775301a98",
"assets/assets/type/Roboto-Regular.ttf": "3e1af3ef546b9e6ecef9f3ba197bf7d2",
"assets/assets/type/SourceSans3.ttf": "8567b207fcd4513d0ea38e9193d13731",
"assets/AssetManifest.bin": "db435fedc462120a6b0f2611edc2574b"};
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
