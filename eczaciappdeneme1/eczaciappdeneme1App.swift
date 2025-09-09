//
//  eczaciappdeneme1App.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

@main
struct eczaciappdeneme1App: App {
    var body: some Scene {
        WindowGroup {
            SplashView()
                .environment(\.diContainer, DIContainer.shared)
        }
    }
}
