/// Bundle keys of the data-driven content. Keys include the `assets/` prefix
/// because they are read with `rootBundle`, not `AssetSource`.
const kanaRouteAsset = 'assets/routes/kana.json';

String lessonAsset(String lessonId) => 'assets/lessons/$lessonId.json';
