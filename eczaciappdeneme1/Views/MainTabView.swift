//
//  MainTabView.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

struct MainTabView: View {
    @Environment(\.diContainer) private var diContainer
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Ana Sayfa")
                }
            
            SearchView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Arama")
                }
            
            CategoriesView()
                .tabItem {
                    Image(systemName: "square.grid.2x2.fill")
                    Text("Kategoriler")
                }
            
            BookmarksView()
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favoriler")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    MainTabView()
        .environment(\.diContainer, DIContainer.shared)
}
