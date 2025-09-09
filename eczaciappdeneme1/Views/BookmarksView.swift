//
//  BookmarksView.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

struct BookmarksView: View {
    @Environment(\.diContainer) private var diContainer
    @StateObject private var viewModel: BookmarksViewModel
    
    init() {
        self._viewModel = StateObject(wrappedValue: DIContainer.shared.makeBookmarksViewModel())
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if !viewModel.showEmptyState {
                    // Search and filter section
                    searchAndFilterSection
                }
                
                // Content
                contentSection
            }
            .navigationTitle("Favoriler")
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                viewModel.loadBookmarkedTerms()
            }
        }
    }
    
    private var searchAndFilterSection: some View {
        VStack(spacing: 12) {
            // Stats
            HStack {
                Text("\(viewModel.totalBookmarkCount) favori terim")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal)
            
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Favorilerde ara...", text: $viewModel.searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                
                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.clearSearch()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
            )
            .padding(.horizontal)
            
            // Category filter
            if !viewModel.availableCategories.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        Button {
                            viewModel.selectCategory(nil)
                        } label: {
                            CategoryFilterChip(
                                title: "Tümü",
                                count: viewModel.totalBookmarkCount,
                                isSelected: viewModel.selectedCategory == nil
                            )
                        }
                        
                        ForEach(viewModel.availableCategories, id: \.self) { category in
                            Button {
                                viewModel.selectCategory(category)
                            } label: {
                                CategoryFilterChip(
                                    title: category.rawValue,
                                    count: viewModel.termCount(for: category),
                                    isSelected: viewModel.selectedCategory == category
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.vertical)
        .background(Color.gray.opacity(0.05))
    }
    
    private var contentSection: some View {
        Group {
            if viewModel.showEmptyState {
                emptyStateView
            } else if viewModel.displayedTerms.isEmpty && !viewModel.isLoading {
                noResultsView
            } else {
                termsListView
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.3))
            
            Text(viewModel.emptyStateTitle)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(viewModel.emptyStateMessage)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            NavigationLink(destination: SearchView()) {
                Text("Terim Ara")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var noResultsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("Sonuç Bulunamadı")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Arama kriterlerinize uygun favori terim bulunamadı.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Filtreleri Temizle") {
                viewModel.clearSearch()
                viewModel.clearCategoryFilter()
            }
            .font(.headline)
            .foregroundColor(.blue)
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var termsListView: some View {
        List {
            ForEach(viewModel.displayedTerms) { term in
                NavigationLink(destination: TermDetailView(term: term)) {
                    BookmarkTermRow(
                        term: term,
                        onRemoveBookmark: {
                            viewModel.removeBookmark(for: term)
                        }
                    )
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button {
                        viewModel.removeBookmark(for: term)
                    } label: {
                        Image(systemName: "heart.slash")
                    }
                    .tint(.red)
                }
            }
        }
        .listStyle(PlainListStyle())
    }
}

struct CategoryFilterChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .medium)
            
            Text("(\(count))")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? Color.red : Color.gray.opacity(0.1))
        )
        .foregroundColor(isSelected ? .white : .primary)
    }
}

struct BookmarkTermRow: View {
    let term: PharmacyTerm
    let onRemoveBookmark: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: term.category.icon)
                    .foregroundColor(colorForCategory(term.category))
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(term.latinName)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(term.turkishName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(term.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(colorForCategory(term.category).opacity(0.1))
                        .cornerRadius(8)
                    
                    Button(action: onRemoveBookmark) {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            Text(term.definition)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            if !term.components.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(Array(term.components.prefix(4)), id: \.self) { component in
                            Text(component)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(colorForCategory(term.category).opacity(0.1))
                                .cornerRadius(4)
                        }
                        
                        if term.components.count > 4 {
                            Text("+\(term.components.count - 4)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func colorForCategory(_ category: TermCategory) -> Color {
        switch category.color {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "brown": return .brown
        case "red": return .red
        case "pink": return .pink
        case "indigo": return .indigo
        default: return .blue
        }
    }
}

#Preview {
    BookmarksView()
        .environment(\.diContainer, DIContainer.shared)
}
