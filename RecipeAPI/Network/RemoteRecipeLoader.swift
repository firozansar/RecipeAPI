//
//  RemoteRecipeLoader.swift
//  RecipeAPI
//
//  Created by Firoz Ansari on 13/10/2020.
//

import Foundation

/// A ``RecipeLoader`` implementation that fetches recipes from a remote URL using an ``HTTPClient``.
///
/// `RemoteRecipeLoader` weakly captures itself during in-flight requests so that completion
/// handlers are not invoked after the loader instance has been deallocated.
public class RemoteRecipeLoader: RecipeLoader {
    let url: URL
    let client: HTTPClient

    /// Creates a remote recipe loader targeting the given URL and HTTP client.
    ///
    /// - Parameters:
    ///   - url: The endpoint URL to request recipes from.
    ///   - client: The ``HTTPClient`` used to execute network requests.
    public init(url: URL, client: HTTPClient) {
        self.url = url
        self.client = client
    }

    /// Requests recipes from the configured URL and maps client errors to ``LoadingError/HTTPClientError``.
    ///
    /// If this loader is deallocated before the underlying ``HTTPClient`` completes, `completion` is not called.
    ///
    /// - Parameter completion: A closure invoked with the resulting ``RecipeLoader/Result``.
    public func load(completion: @escaping (RecipeLoader.Result) -> Void) {
        client.get(from: url, completion: strongify(weak: self, closure: { _, result in
            switch result {
            case let .success(items):
                completion(.success(items))
            case .failure:
                completion(.failure(.HTTPClientError))
            }
        }))
    }
}
