//
//  SearchView.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

struct SearchView: View {
    @Environment(\.diContainer) private var diContainer
    @StateObject private var viewModel: SearchViewModel
    
    init() {
        self._viewModel = StateObject(wrappedValue: DIContainer.shared.makeSearchViewModel())
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                searchSection
                
                // Content
                if viewModel.searchText.isEmpty {
                    searchHistorySection
                } else {
                    searchResultsSection
                }
            }
            .navigationTitle("Arama")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showFilterSheet = true
                    } label: {
                        Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showFilterSheet) {
                SearchFilterView(viewModel: viewModel)
            }
        }
    }
    
    private var searchSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Terim, bileşen veya açıklama ara...", text: $viewModel.searchText)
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
            
            // Active filters indicator
            if viewModel.hasActiveFilters {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        if viewModel.filter.onlyBookmarked {
                            FilterChip(title: "Sadece Favoriler", onRemove: {
                                var newFilter = viewModel.filter
                                newFilter.onlyBookmarked = false
                                viewModel.applyFilter(newFilter)
                            })
                        }
                        
                        if viewModel.filter.categories.count != TermCategory.allCases.count {
                            FilterChip(title: viewModel.filteredCategoriesText, onRemove: {
                                viewModel.selectAllCategories()
                            })
                        }
                        
                        if viewModel.filter.sortBy != .alphabetical {
                            FilterChip(title: viewModel.filter.sortBy.rawValue, onRemove: {
                                var newFilter = viewModel.filter
                                newFilter.sortBy = .alphabetical
                                viewModel.applyFilter(newFilter)
                            })
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding()
    }
    
    private var searchHistorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !viewModel.searchHistory.isEmpty {
                HStack {
                    Text("Son Aramalar")
                        .font(.headline)
                    Spacer()
                    Button("Temizle") {
                        viewModel.clearSearchHistory()
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .padding(.horizontal)
                
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.searchHistory, id: \.self) { searchTerm in
                        SearchHistoryRow(
                            searchTerm: searchTerm,
                            onTap: {
                                viewModel.searchFromHistory(searchTerm)
                            },
                            onRemove: {
                                viewModel.removeFromHistory(searchTerm)
                            }
                        )
                    }
                }
                .padding(.horizontal)
            }
            
            Spacer()
            
            // Empty state for no history
            if viewModel.searchHistory.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("Arama Yapın")
                        .font(.title2)
                        .fontWeight(.medium)
                    
                    Text("Tıbbi terimleri, ilaç isimlerini, bitki adlarını ve daha fazlasını arayabilirsiniz.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Results header
            HStack {
                Text("\(viewModel.searchResults.count) sonuç")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if viewModel.isSearching {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            
            // Results list
            if viewModel.searchResults.isEmpty && !viewModel.isSearching {
                VStack(spacing: 16) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("Sonuç Bulunamadı")
                        .font(.title2)
                        .fontWeight(.medium)
                    
                    Text("'\(viewModel.searchText)' için sonuç bulunamadı. Farklı anahtar kelimeler deneyin.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.searchResults) { result in
                        NavigationLink(destination: TermDetailView(term: result.term)) {
                            SearchResultRow(result: result)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
    }
}

struct SearchFilterView: View {
    @ObservedObject var viewModel: SearchViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var tempFilter: TermFilter
    
    init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
        self._tempFilter = State(initialValue: viewModel.filter)
    }
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                // Categories
                VStack(alignment: .leading, spacing: 12) {
                    Text("Kategoriler")
                        .font(.headline)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(TermCategory.allCases, id: \.self) { category in
                            Button {
                                if tempFilter.categories.contains(category) {
                                    tempFilter.categories.remove(category)
                                } else {
                                    tempFilter.categories.insert(category)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: category.icon)
                                    Text(category.rawValue)
                                        .font(.caption)
                                    Spacer()
                                    if tempFilter.categories.contains(category) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.blue)
                                    }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(tempFilter.categories.contains(category) ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    HStack {
                        Button("Tümünü Seç") {
                            tempFilter.categories = Set(TermCategory.allCases)
                        }
                        .font(.caption)
                        
                        Button("Hiçbirini Seçme") {
                            tempFilter.categories.removeAll()
                        }
                        .font(.caption)
                        
                        Spacer()
                    }
                }
                
                Divider()
                
                // Sort options
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sıralama")
                        .font(.headline)
                    
                    ForEach(TermFilter.SortOption.allCases, id: \.self) { option in
                        Button {
                            tempFilter.sortBy = option
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                Spacer()
                                if tempFilter.sortBy == option {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(tempFilter.sortBy == option ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                
                Divider()
                
                // Other options
                VStack(alignment: .leading, spacing: 12) {
                    Text("Diğer Seçenekler")
                        .font(.headline)
                    
                    Toggle("Sadece Favoriler", isOn: $tempFilter.onlyBookmarked)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.1))
                        )
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Filtreler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Uygula") {
                        viewModel.applyFilter(tempFilter)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

struct SearchHistoryRow: View {
    let searchTerm: String
    let onTap: () -> Void
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onTap) {
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.gray)
                    
                    Text(searchTerm)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.05))
        )
    }
}

struct SearchResultRow: View {
    let result: SearchResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: result.term.category.icon)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.term.latinName)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(result.term.turkishName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack {
                    Text(result.term.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(6)
                    
                    if result.term.isBookmarked {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Text(result.term.definition)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}

struct FilterChip: View {
    let title: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .lineLimit(1)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.caption2)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    SearchView()
        .environment(\.diContainer, DIContainer.shared)
}
