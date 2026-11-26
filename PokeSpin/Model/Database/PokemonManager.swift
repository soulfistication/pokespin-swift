//
//  PokemonManager.swift
//  PokeSpin
//
//  Created by Ivan Almada on 10/4/23.
//  Copyright © 2023 Ivan Almada. All rights reserved.
//

import UIKit
import SwiftData

@MainActor
struct PokemonManager: IPokemonStorage {
    
    static var modelContainer: ModelContainer = {
        DataStack.createModelContainer()
    }()

    @MainActor
    static var modelContext: ModelContext {
        modelContainer.mainContext
    }
    
    @MainActor
    static func getModelContext() -> ModelContext? {
        return modelContext
    }

    @MainActor
    static func fetchPokemon(number: Int) -> Pokemon? {
        guard let modelContext = getModelContext() else { return nil }
        
        let pokemonId = Int64(number)
        
        let descriptor = FetchDescriptor<Pokemon>(
            predicate: #Predicate<Pokemon> { $0.id == pokemonId }
        )
        
        do {
            let results = try modelContext.fetch(descriptor)
            return results.first
        } catch {
            print("Error fetching Pokemon: \(error)")
            return nil
        }
    }

    @MainActor
    static func add(pokemon: Pokemon) {
        guard let modelContext = getModelContext() else { return }
        
        DispatchQueue.main.async {
            modelContext.insert(pokemon)
            do {
                try modelContext.save()
            } catch {
                print("Error saving Pokemon: \(error)")
            }
        }
    }

    @MainActor
    static func fetchPokemons() -> [Pokemon] {
        guard let modelContext = getModelContext() else { return [Pokemon]() }
        
        let descriptor = FetchDescriptor<Pokemon>()
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching Pokemons: \(error)")
            return [Pokemon]()
        }
    }

    @MainActor
    static func deletePokemon(number: Int) {
        guard let modelContext = getModelContext() else { return }
        guard let pokemon = self.fetchPokemon(number: number) else { return }
        
        modelContext.delete(pokemon)
        
        do {
            try modelContext.save()
        } catch {
            print("Error deleting Pokemon: \(error)")
        }
    }

    @MainActor
    static func deletePokemons() {
        guard let modelContext = getModelContext() else { return }
        
        let pokemons = PokemonManager.fetchPokemons()
        pokemons.forEach { modelContext.delete($0) }
        
        do {
            try modelContext.save()
        } catch {
            print("Error deleting Pokemons: \(error)")
        }
    }

}
