# RecipeAPI

`RecipeAPI` is a lightweight iOS framework written in Swift that defines recipe data models and a testable, protocol-driven networking abstraction for loading remote recipe lists.

## Requirements

- **iOS**: 27.2+
- **Xcode**: 27.2+
- **Swift**: 5.0+ (Swift 6 concurrency-ready models)

## Architecture

The framework separates domain models from networking transport via small, mockable protocols:

| Component | Description |
| --- | --- |
| `Recipe` | `Codable`, `Equatable`, `Sendable` model representing a recipe (`name`, `ingredients`, `steps`, `timers`, `imageURL`, `originalURL`). Equality compares `name`. |
| `Ingredient` | `Codable`, `Equatable`, `Sendable` model representing an ingredient (`quantity`, `name`, `type`). |
| `RecipeList` | Typealias for `[Recipe]`. |
| `RecipeLoader` | Protocol defining `load(completion:)` returning `Result<RecipeList, LoadingError>`. |
| `LoadingError` | Error enum returned by `RecipeLoader` (`.HTTPClientError`). |
| `HTTPClient` | Protocol defining `get(from:completion:)` returning `Result<RecipeList, Error>`. |
| `RemoteRecipeLoader` | Concrete `RecipeLoader` backed by an `HTTPClient` and target `URL`. Weakly captures itself so completions are not delivered after deallocation. |
| `strongify` | Utility helpers for the weak-strong capture pattern in escaping closures. |

## Usage

Implement `HTTPClient` with your preferred networking layer (for example, `URLSession`) and inject it into `RemoteRecipeLoader`:

```swift
import Foundation
import RecipeAPI

final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func get(from url: URL, completion: @escaping (HTTPClient.Result) -> Void) {
        session.dataTask(with: url) { data, response, error in
            if let error {
                completion(.failure(error))
                return
            }
            guard let data else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }
            do {
                let recipes = try JSONDecoder().decode(RecipeList.self, from: data)
                completion(.success(recipes))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}

let url = URL(string: "https://example.com/recipes.json")!
let loader = RemoteRecipeLoader(url: url, client: URLSessionHTTPClient())

loader.load { result in
    switch result {
    case let .success(recipes):
        print("Loaded \(recipes.count) recipes")
    case let .failure(error):
        print("Failed to load recipes: \(error)")
    }
}
```

## Project Structure

```text
RecipeAPI/
├── Model/
│   ├── Ingredient.swift
│   └── Recipe.swift
├── Network/
│   ├── HTTPClient.swift
│   ├── HelperFunctions.swift
│   ├── RecipeLoader.swift
│   └── RemoteRecipeLoader.swift
├── Info.plist
└── RecipeAPI.h

RecipeAPITests/
├── HelperFunctionsTests.swift
├── RecipeAPITests.swift
├── RemoteRecipeLoaderTests.swift
├── XCTest+Helpers.swift
└── XCTest+MemoryLeakTracking.swift
```

## Building & Running Tests

### Xcode

Open `RecipeAPI.xcodeproj`, select the **RecipeAPI** scheme and an iOS 27.2 Simulator destination, and press **Cmd + U**.

### Command Line

```bash
xcodebuild test \
  -project RecipeAPI.xcodeproj \
  -scheme RecipeAPI \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

### Generating Documentation (DocC)

```bash
xcodebuild docbuild \
  -project RecipeAPI.xcodeproj \
  -scheme RecipeAPI \
  -destination 'generic/platform=iOS Simulator'
```
