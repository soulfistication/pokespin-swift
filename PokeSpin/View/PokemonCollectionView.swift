//
//  PokemonCollectionView.swift
//  PokeSpin
//
//  Created by Ivan Almada on 2024.
//  Copyright © 2024 Ivan Almada. All rights reserved.
//

import SwiftUI

struct SlotMachineTarget: Identifiable {
    let id = UUID()
    let pokemonNumber: Int
}

struct PokemonCollectionView: View {
    @State private var showStats = false
    @State private var unlockedCount = 0
    @State private var activeSlotTarget: SlotMachineTarget?
    
    private let gameStats = GameStats.shared
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            
            VStack(spacing: 0) {
                // Progress section
                VStack(spacing: 12) {
                    ProgressView(value: gameStats.collectionProgress / 100.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: .green))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                        .padding(.horizontal)
                    
                    Text("Collection: \(unlockedCount)/\(Constants.numberOfPokemonsDisplayed) (\(String(format: "%.0f", gameStats.collectionProgress))%)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.darkGray)
                }
                .padding(.top)
                .padding(.horizontal)
                .padding(.bottom, 8)
                
                // Collection grid
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(1...Constants.numberOfPokemonsDisplayed, id: \.self) { pokemonNumber in
                            PokemonCellView(pokemonNumber: pokemonNumber)
                                .onTapGesture {
                                    handleTap(pokemonNumber: pokemonNumber)
                                }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Pokédex")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Stats") {
                    showStats = true
                }
            }
        }
        .onAppear {
            updateProgress()
        }
        .sheet(item: $activeSlotTarget) { target in
            if let pokemon = PokemonManager.fetchPokemon(number: target.pokemonNumber) {
                if pokemon.isUnlocked {
                    SuccessView(pokemonNumber: target.pokemonNumber) {
                        updateProgress()
                    }
                } else {
                    SlotMachineView(pokemonNumber: target.pokemonNumber) {
                        updateProgress()
                    }
                }
            } else {
                SlotMachineView(pokemonNumber: target.pokemonNumber) {
                    updateProgress()
                }
            }
        }
        .alert("Game Statistics", isPresented: $showStats) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(statsMessage)
        }
    }
    
    private var statsMessage: String {
        let stats = gameStats
        return """
        📊 Game Statistics
        
        Total Spins: \(stats.totalSpins)
        Wins: \(stats.totalWins)
        Losses: \(stats.totalLosses)
        Win Rate: \(String(format: "%.1f", stats.winRate))%
        
        Collection Progress: \(String(format: "%.0f", stats.collectionProgress))%
        Energy: \(stats.energy)/\(stats.maxEnergy)
        """
    }
    
    private func updateProgress() {
        unlockedCount = PokemonManager.fetchPokemons().filter { $0.isUnlocked }.count
    }
    
    private func handleTap(pokemonNumber: Int) {
        self.activeSlotTarget = SlotMachineTarget(pokemonNumber: pokemonNumber)
    }

}
