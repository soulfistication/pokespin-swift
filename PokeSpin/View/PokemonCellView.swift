//
//  PokemonCellView.swift
//  PokeSpin
//
//  Created by Ivan Almada on 2024.
//  Copyright © 2024 Ivan Almada. All rights reserved.
//

import SwiftUI
import SwiftData

struct PokemonCellView: View {
    let pokemonNumber: Int

    @Query private var matchingPokemon: [Pokemon]

    init(pokemonNumber: Int) {
        self.pokemonNumber = pokemonNumber
        let targetNumber = Int64(pokemonNumber)
        _matchingPokemon = Query(
            filter: #Predicate<Pokemon> { item in
                item.id == targetNumber // Adjust `number` to match your @Model property name
            }
        )
    }

    private var isUnlocked: Bool {
        matchingPokemon.first?.isUnlocked ?? false
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.creamyBlue)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                )
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)

            if isUnlocked {
                Image(String(pokemonNumber))
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            } else {
                VStack {
                    Text("#\(pokemonNumber)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.darkGray)

                    Image(systemName: "lock.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.systemGray5)
            }
        }
        .frame(height: 100)
    }
}

extension Color {
    static let systemGray5 = Color(uiColor: .systemGray5)
    static let darkGray = Color(uiColor: .darkGray)
}
