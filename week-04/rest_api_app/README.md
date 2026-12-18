# rest_api_app — Mobile Game and App Development, Week 4 (Lessons 74–78)

- **Lesson 74** Case Study: How to Get the Images list from Camera? — captured-images list (`IMG_001.jpg`, …) shown as chips; real camera capture is in `permissions_image_app` (Lessons 69–73).
- **Lesson 75** What is REST API? — `ProductApi` GETs `https://fakestoreapi.com/products?limit=5`.
- **Lesson 76** What is JSON? — `jsonDecode` in `parseProductList`.
- **Lesson 77** How to Fetch Data from the Server? — `http.get` with HTTP-200 check, `FutureBuilder` loading / error / data states, refresh button.
- **Lesson 78** What is Model Class? — `Product` model with `fromJson` / `toJson` (`lib/models/product.dart`).

The API fetcher is injectable, so tests use a fake JSON response and never touch the network.

Verified 18 Dec 2026: `flutter analyze` + `flutter test` (see PRACTICE-RECORD.md).
