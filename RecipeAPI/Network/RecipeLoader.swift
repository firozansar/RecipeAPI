//
//  RecipeLoader.swift
//  RecipeAPI
//
//  Created by Firoz Ansari on 13/10/2020.
//

import Foundation

/// An abstraction for loading a list of ``Recipe`` items asynchronously.
public protocol RecipeLoader {
    /// The outcome of a recipe load operation, containing either a ``RecipeList`` or a ``LoadingError``.
    typealias Result = Swift.Result<RecipeList, LoadingError>

    /// Loads recipes and delivers the outcome to the provided completion handler.
    ///
    /// - Parameter completion: A closure invoked with the loaded ``RecipeList`` or a ``LoadingError``.
    func load(completion: @escaping (Result) -> Void)
}

/// Errors that can occur while loading recipes through a ``RecipeLoader``.
public enum LoadingError: Error {
    /// The underlying ``HTTPClient`` failed to complete the request.
    case HTTPClientError
}

