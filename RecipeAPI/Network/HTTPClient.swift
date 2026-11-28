//
//  HTTPClient.swift
//  RecipeAPI
//
//  Created by Firoz Ansari on 13/10/2020.
//

import Foundation

/// An abstraction for performing HTTP GET requests that return a ``RecipeList``.
public protocol HTTPClient {
    /// The outcome of an HTTP request, containing either a decoded ``RecipeList`` or an underlying error.
    typealias Result = Swift.Result<RecipeList, Error>

    /// Performs a GET request to the specified URL and invokes `completion` with the result.
    ///
    /// - Parameters:
    ///   - url: The remote endpoint to request recipes from.
    ///   - completion: A closure called once the request completes with either a ``RecipeList`` or an error.
    func get(from url: URL, completion: @escaping (Result) -> Void)
}
