//
//  BookmarksViewModel.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation
import Combine

@MainActor
class BookmarksViewModel: BaseViewModel {
    @Published var bookmarkedTerms: [PharmacyTerm] = []
    @Published var groupedTerms: [TermCategory: [PharmacyTerm]] = [:]
    @Published var selectedCategory: TermCategory?
    @Published var searchText: String = ""
    @Published var filteredTerms: [PharmacyTerm] = []
    @Published var showEmptyState: Bool = false
    
    private let pharmacyTermService: PharmacyTermServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(pharmacyTermService: PharmacyTermServiceProtocol) {
        self.pharmacyTermService = pharmacyTermService
        super.init()
        setupSearchFilter()
        loadBookmarkedTerms()
    }
    
    private func setupSearchFilter() {
        Publishers.CombineLatest3($bookmarkedTerms, $searchText, $selectedCategory)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] terms, searchText, selectedCategory in
                self?.filterTerms(terms: terms, searchText: searchText, selectedCategory: selectedCategory)
            }
            .store(in: &cancellables)
    }
    
    func loadBookmarkedTerms() {
        Task {
            await performAsyncOperation {
                let bookmarked = try await self.pharmacyTermService.getBookmarkedTerms()
                self.bookmarkedTerms = bookmarked.sorted { $0.latinName.lowercased() < $1.latinName.lowercased() }
                self.groupTermsByCategory()
                self.showEmptyState = self.bookmarkedTerms.isEmpty
            }
        }
    }
    
    private func groupTermsByCategory() {
        groupedTerms = Dictionary(grouping: bookmarkedTerms) { $0.category }
    }
    
    private func filterTerms(terms: [PharmacyTerm], searchText: String, selectedCategory: TermCategory?) {
        var filtered = terms
        
        // Filter by category if selected
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            let lowercaseSearch = searchText.lowercased()
            filtered = filtered.filter { term in
                term.latinName.lowercased().contains(lowercaseSearch) ||
                term.turkishName.lowercased().contains(lowercaseSearch) ||
                term.definition.lowercased().contains(lowercaseSearch) ||
                term.synonyms.contains { $0.lowercased().contains(lowercaseSearch) }
            }
        }
        
        filteredTerms = filtered
    }
    
    func removeBookmark(for term: PharmacyTerm) {
        Task {
            await performAsyncOperation {
                _ = try await self.pharmacyTermService.toggleBookmark(for: term.id)
                await self.loadBookmarkedTerms() // Reload to get updated list
            }
        }
    }
    
    func selectCategory(_ category: TermCategory?) {
        selectedCategory = category
    }
    
    func clearSearch() {
        searchText = ""
    }
    
    func clearCategoryFilter() {
        selectedCategory = nil
    }
    
    func refresh() async {
        await loadBookmarkedTerms()
    }
    
    var availableCategories: [TermCategory] {
        Array(groupedTerms.keys).sorted { $0.rawValue < $1.rawValue }
    }
    
    var displayedTerms: [PharmacyTerm] {
        if searchText.isEmpty && selectedCategory == nil {
            return bookmarkedTerms
        } else {
            return filteredTerms
        }
    }
    
    var hasFilters: Bool {
        !searchText.isEmpty || selectedCategory != nil
    }
    
    var categoryFilterText: String {
        selectedCategory?.rawValue ?? "Tüm Kategoriler"
    }
    
    func termCount(for category: TermCategory) -> Int {
        groupedTerms[category]?.count ?? 0
    }
    
    var totalBookmarkCount: Int {
        bookmarkedTerms.count
    }
    
    var emptyStateTitle: String {
        if hasFilters {
            return "Sonuç Bulunamadı"
        } else {
            return "Henüz Favori Yok"
        }
    }
    
    var emptyStateMessage: String {
        if hasFilters {
            return "Arama kriterlerinize uygun favori terim bulunamadı. Filtrelerinizi değiştirmeyi deneyin."
        } else {
            return "Beğendiğiniz terimleri favorilere ekleyerek buradan kolayca erişebilirsiniz."
        }
    }
}
