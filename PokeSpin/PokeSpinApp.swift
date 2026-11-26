//
//  PokeSpinApp.swift
//  PokeSpin
//
//  Created by Auto on 2024.
//  Copyright © 2024 Auto. All rights reserved.
//

import SwiftUI
import SwiftData

@main
struct PokeSpinApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(DataStack.createModelContainer())
        }
    }
}

