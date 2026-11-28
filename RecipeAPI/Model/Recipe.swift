//
//  Recipe.swift
//  RecipeAPI
//
//  Created by Firoz Ansari on 13/10/2020.
//

import Foundation

/// A collection of ``Recipe`` items.
public typealias RecipeList = [Recipe]

/// A model representing a cooking recipe with its ingredients, preparation steps, timers, and links.
///
/// Two `Recipe` values are considered equal when their ``name`` values match.
public struct Recipe: Codable, Equatable, Sendable {

    /// The display title of the recipe.
    public let name: String

    /// The list of ingredients required to prepare the recipe.
    public let ingredients: [Ingredient]

    /// Ordered preparation instructions for the recipe.
    public let steps: [String]

    /// Duration values (in minutes) corresponding to each preparation step.
    public let timers: [Int]

    /// A URL string pointing to an image of the finished dish.
    public let imageURL: String

    /// A URL string pointing to the original source of the recipe.
    public let originalURL: String

    /// Creates a new recipe instance.
    ///
    /// - Parameters:
    ///   - name: The display title of the recipe.
    ///   - ingredients: The ingredients required to prepare the recipe.
    ///   - steps: Ordered preparation instructions.
    ///   - timers: Duration values corresponding to the preparation steps.
    ///   - imageURL: A URL string for the recipe image.
    ///   - originalURL: A URL string for the original recipe source.
    public init(name: String, ingredients: [Ingredient], steps: [String], timers: [Int], imageURL: String, originalURL: String) {
        self.name = name
        self.ingredients = ingredients
        self.steps = steps
        self.timers = timers
        self.imageURL = imageURL
        self.originalURL = originalURL
    }

    /// Returns a Boolean value indicating whether two recipes have the same ``name``.
    public static func == (lhs: Recipe, rhs: Recipe) -> Bool {
        return lhs.name == rhs.name
    }

}
