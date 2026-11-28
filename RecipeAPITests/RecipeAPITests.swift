//
//  RecipeAPITests.swift
//  RecipeAPITests
//
//  Created by Firoz Ansari on 13/10/2020.
//

import XCTest
@testable import RecipeAPI

final class RecipeAPITests: XCTestCase {

    // MARK: - Ingredient Tests

    func test_ingredient_initSetsProperties() {
        let ingredient = Ingredient(quantity: "2 cups", name: "flour", type: "baking")

        XCTAssertEqual(ingredient.quantity, "2 cups")
        XCTAssertEqual(ingredient.name, "flour")
        XCTAssertEqual(ingredient.type, "baking")
    }

    func test_ingredient_equatableComparesAllFields() {
        let base = Ingredient(quantity: "1", name: "beef", type: "meat")

        XCTAssertEqual(base, Ingredient(quantity: "1", name: "beef", type: "meat"))
        XCTAssertNotEqual(base, Ingredient(quantity: "2", name: "beef", type: "meat"))
        XCTAssertNotEqual(base, Ingredient(quantity: "1", name: "chicken", type: "meat"))
        XCTAssertNotEqual(base, Ingredient(quantity: "1", name: "beef", type: "poultry"))
    }

    func test_ingredient_codableRoundTrip() throws {
        let original = Ingredient(quantity: "500g", name: "tomatoes", type: "produce")

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Ingredient.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func test_ingredient_decodingFailsOnMissingRequiredField() {
        let invalidJSON = Data(#"{"quantity": "1", "name": "salt"}"#.utf8)

        XCTAssertThrowsError(try JSONDecoder().decode(Ingredient.self, from: invalidJSON))
    }

    // MARK: - Recipe Tests

    func test_recipe_initSetsAllProperties() {
        let ingredients = [
            Ingredient(quantity: "200g", name: "pasta", type: "grain"),
            Ingredient(quantity: "1 tbsp", name: "olive oil", type: "condiment")
        ]
        let recipe = Recipe(
            name: "Garlic Pasta",
            ingredients: ingredients,
            steps: ["Boil pasta", "Toss with oil"],
            timers: [10, 2],
            imageURL: "https://example.com/pasta.jpg",
            originalURL: "https://example.com/pasta"
        )

        XCTAssertEqual(recipe.name, "Garlic Pasta")
        XCTAssertEqual(recipe.ingredients, ingredients)
        XCTAssertEqual(recipe.steps, ["Boil pasta", "Toss with oil"])
        XCTAssertEqual(recipe.timers, [10, 2])
        XCTAssertEqual(recipe.imageURL, "https://example.com/pasta.jpg")
        XCTAssertEqual(recipe.originalURL, "https://example.com/pasta")
    }

    func test_recipe_equalityIsBasedOnName() {
        let recipe1 = Recipe(
            name: "Pancakes",
            ingredients: [Ingredient(quantity: "1 cup", name: "flour", type: "baking")],
            steps: ["Mix"],
            timers: [5],
            imageURL: "https://example.com/1.jpg",
            originalURL: "https://example.com/1"
        )
        let sameNameDifferentDetails = Recipe(
            name: "Pancakes",
            ingredients: [],
            steps: ["Cook"],
            timers: [10],
            imageURL: "https://example.com/2.jpg",
            originalURL: "https://example.com/2"
        )
        let differentNameSameDetails = Recipe(
            name: "Waffles",
            ingredients: recipe1.ingredients,
            steps: recipe1.steps,
            timers: recipe1.timers,
            imageURL: recipe1.imageURL,
            originalURL: recipe1.originalURL
        )

        XCTAssertEqual(recipe1, sameNameDifferentDetails)
        XCTAssertNotEqual(recipe1, differentNameSameDetails)
    }

    func test_recipe_codableRoundTripPreservesAllFields() throws {
        let original = Recipe(
            name: "Roast Chicken",
            ingredients: [
                Ingredient(quantity: "1 whole", name: "chicken", type: "meat"),
                Ingredient(quantity: "2 cloves", name: "garlic", type: "produce")
            ],
            steps: ["Season chicken", "Roast at 200C"],
            timers: [10, 60],
            imageURL: "https://example.com/chicken.jpg",
            originalURL: "https://example.com/chicken"
        )

        let data = try JSONEncoder().encode([original])
        let decoded = try JSONDecoder().decode(RecipeList.self, from: data)

        XCTAssertEqual(decoded.count, 1)
        let first = try XCTUnwrap(decoded.first)
        XCTAssertEqual(first.name, original.name)
        XCTAssertEqual(first.ingredients, original.ingredients)
        XCTAssertEqual(first.steps, original.steps)
        XCTAssertEqual(first.timers, original.timers)
        XCTAssertEqual(first.imageURL, original.imageURL)
        XCTAssertEqual(first.originalURL, original.originalURL)
    }

    func test_recipe_decodesFromJSONPayload() throws {
        let json = """
        [
            {
                "name": "Tomato Soup",
                "ingredients": [
                    { "quantity": "4", "name": "tomatoes", "type": "produce" }
                ],
                "steps": ["Chop", "Simmer"],
                "timers": [5, 20],
                "imageURL": "https://example.com/soup.png",
                "originalURL": "https://example.com/soup"
            }
        ]
        """

        let recipes = try JSONDecoder().decode(RecipeList.self, from: Data(json.utf8))

        XCTAssertEqual(recipes.count, 1)
        XCTAssertEqual(recipes[0].name, "Tomato Soup")
        XCTAssertEqual(recipes[0].ingredients, [Ingredient(quantity: "4", name: "tomatoes", type: "produce")])
        XCTAssertEqual(recipes[0].steps, ["Chop", "Simmer"])
        XCTAssertEqual(recipes[0].timers, [5, 20])
        XCTAssertEqual(recipes[0].imageURL, "https://example.com/soup.png")
        XCTAssertEqual(recipes[0].originalURL, "https://example.com/soup")
    }

    func test_recipe_decodingFailsOnMalformedJSON() {
        let invalidJSON = Data(#"{"name": "Incomplete Recipe"}"#.utf8)

        XCTAssertThrowsError(try JSONDecoder().decode(Recipe.self, from: invalidJSON))
    }

}
