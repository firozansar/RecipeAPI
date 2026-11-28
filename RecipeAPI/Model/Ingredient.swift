//
//  Ingredient.swift
//  RecipeAPI
//
//  Created by Firoz Ansari on 13/10/2020.
//

import Foundation

/// A single ingredient entry used in a ``Recipe``.
public struct Ingredient: Codable, Equatable, Sendable {
    /// The measurement or amount needed (for example, `"1 cup"` or `"200g"`).
    let quantity: String

    /// The ingredient name (for example, `"beef"` or `"olive oil"`).
    let name: String

    /// The category or food group of the ingredient (for example, `"meat"` or `"produce"`).
    let type: String

    /// Creates a new ingredient instance.
    ///
    /// - Parameters:
    ///   - quantity: The measurement or amount needed.
    ///   - name: The ingredient name.
    ///   - type: The category or food group of the ingredient.
    public init(quantity: String, name: String, type: String) {
        self.quantity = quantity
        self.name = name
        self.type = type
    }
}

