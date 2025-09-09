//
//  HomeViewModel.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation
import Combine

@MainActor
class HomeViewModel: BaseViewModel {
    @Published var categories: [TermCategory] = TermCategory.allCases
    @Published var recentTerms: [PharmacyTerm] = []
    @Published var featuredTerms: [PharmacyTerm] = []
    @Published var searchText: String = ""
    @Published var quickSearchResults: [SearchResult] = []
    
    private let pharmacyTermService: PharmacyTermServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(pharmacyTermService: PharmacyTermServiceProtocol) {
        self.pharmacyTermService = pharmacyTermService
        super.init()
        setupSearchDebounce()
        loadInitialData()
    }
    
    private func setupSearchDebounce() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                Task {
                    await self?.performQuickSearch(searchText)
                }
            }
            .store(in: &cancellables)
    }
    
    private func loadInitialData() {
        Task {
            await loadRecentTerms()
            await loadFeaturedTerms()
        }
    }
    
    func loadRecentTerms() async {
        await performAsyncOperation {
            let allTerms = try await self.pharmacyTermService.getAllTerms()
            self.recentTerms = Array(allTerms.sorted { $0.createdAt > $1.createdAt }.prefix(5))
        }
    }
    
    func loadFeaturedTerms() async {
        await performAsyncOperation {
            let allTerms = try await self.pharmacyTermService.getAllTerms()
            // Featured terms could be most bookmarked, most viewed, or manually curated
            self.featuredTerms = Array(allTerms.shuffled().prefix(3))
        }
    }
    
    private func performQuickSearch(_ query: String) async {
        guard !query.isEmpty else {
            quickSearchResults = []
            return
        }
        
        let filter = TermFilter(searchText: query)
        await performAsyncOperation {
            let results = try await self.pharmacyTermService.searchTerms(query: query, filter: filter)
            self.quickSearchResults = Array(results.prefix(5)) // Limit quick search results
        }
    }
    
    func getTermCount(for category: TermCategory) async -> Int {
        guard let terms = await performAsyncOperation({
            try await self.pharmacyTermService.getTermsByCategory(category)
        }) else {
            return 0
        }
        return terms.count
    }
    
    func clearSearch() {
        searchText = ""
        quickSearchResults = []
    }
    
    func refresh() async {
        await loadRecentTerms()
        await loadFeaturedTerms()
    }
}
