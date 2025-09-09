//
//  SearchViewModel.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation
import Combine

@MainActor
class SearchViewModel: BaseViewModel {
    @Published var searchText: String = ""
    @Published var searchResults: [SearchResult] = []
    @Published var filter: TermFilter = TermFilter()
    @Published var showFilterSheet: Bool = false
    @Published var searchHistory: [String] = []
    @Published var isSearching: Bool = false
    
    private let pharmacyTermService: PharmacyTermServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private let maxHistoryItems = 10
    
    init(pharmacyTermService: PharmacyTermServiceProtocol) {
        self.pharmacyTermService = pharmacyTermService
        super.init()
        setupSearchDebounce()
        loadSearchHistory()
    }
    
    private func setupSearchDebounce() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                Task {
                    await self?.performSearch()
                }
            }
            .store(in: &cancellables)
        
        // Also observe filter changes
        $filter
            .dropFirst()
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                Task {
                    await self?.performSearch()
                }
            }
            .store(in: &cancellables)
    }
    
    func performSearch() async {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = []
            isSearching = false
            return
        }
        
        isSearching = true
        
        await performAsyncOperation {
            var updatedFilter = self.filter
            updatedFilter.searchText = self.searchText
            
            let results = try await self.pharmacyTermService.searchTerms(
                query: self.searchText,
                filter: updatedFilter
            )
            
            self.searchResults = results
            self.isSearching = false
            
            // Add to search history
            self.addToSearchHistory(self.searchText)
        }
    }
    
    func applyFilter(_ newFilter: TermFilter) {
        filter = newFilter
        showFilterSheet = false
    }
    
    func clearFilter() {
        filter = TermFilter()
        showFilterSheet = false
    }
    
    func selectCategory(_ category: TermCategory) {
        if filter.categories.contains(category) {
            filter.categories.remove(category)
        } else {
            filter.categories.insert(category)
        }
    }
    
    func selectAllCategories() {
        filter.categories = Set(TermCategory.allCases)
    }
    
    func deselectAllCategories() {
        filter.categories.removeAll()
    }
    
    func searchFromHistory(_ historyItem: String) {
        searchText = historyItem
    }
    
    func clearSearchHistory() {
        searchHistory.removeAll()
        saveSearchHistory()
    }
    
    func removeFromHistory(_ item: String) {
        searchHistory.removeAll { $0 == item }
        saveSearchHistory()
    }
    
    private func addToSearchHistory(_ searchTerm: String) {
        let trimmedTerm = searchTerm.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTerm.isEmpty, !searchHistory.contains(trimmedTerm) else { return }
        
        searchHistory.insert(trimmedTerm, at: 0)
        
        // Keep only recent items
        if searchHistory.count > maxHistoryItems {
            searchHistory = Array(searchHistory.prefix(maxHistoryItems))
        }
        
        saveSearchHistory()
    }
    
    private func loadSearchHistory() {
        if let data = UserDefaults.standard.data(forKey: "SearchHistory"),
           let history = try? JSONDecoder().decode([String].self, from: data) {
            searchHistory = history
        }
    }
    
    private func saveSearchHistory() {
        if let data = try? JSONEncoder().encode(searchHistory) {
            UserDefaults.standard.set(data, forKey: "SearchHistory")
        }
    }
    
    func clearSearch() {
        searchText = ""
        searchResults = []
        isSearching = false
    }
    
    var hasActiveFilters: Bool {
        filter.categories.count != TermCategory.allCases.count ||
        filter.onlyBookmarked ||
        filter.sortBy != .alphabetical
    }
    
    var filteredCategoriesText: String {
        if filter.categories.isEmpty {
            return "Kategori seçilmedi"
        } else if filter.categories.count == TermCategory.allCases.count {
            return "Tüm kategoriler"
        } else {
            return filter.categories.map { $0.rawValue }.joined(separator: ", ")
        }
    }
}
