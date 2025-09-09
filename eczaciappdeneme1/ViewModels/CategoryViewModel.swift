//
//  CategoryViewModel.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation
import Combine

@MainActor
class CategoryViewModel: BaseViewModel {
    @Published var category: TermCategory
    @Published var terms: [PharmacyTerm] = []
    @Published var filteredTerms: [PharmacyTerm] = []
    @Published var searchText: String = ""
    @Published var sortOption: TermFilter.SortOption = .alphabetical
    
    private let pharmacyTermService: PharmacyTermServiceProtocol
    
    init(category: TermCategory, pharmacyTermService: PharmacyTermServiceProtocol) {
        self.category = category
        self.pharmacyTermService = pharmacyTermService
        super.init()
        loadTerms()
        setupSearchAndSort()
    }
    
    private func setupSearchAndSort() {
        // Combine search text and sort option changes
        Publishers.CombineLatest($searchText, $sortOption)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.filterAndSortTerms()
            }
            .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    func loadTerms() {
        Task {
            await performAsyncOperation {
                let categoryTerms = try await self.pharmacyTermService.getTermsByCategory(self.category)
                self.terms = categoryTerms
                self.filterAndSortTerms()
            }
        }
    }
    
    private func filterAndSortTerms() {
        var filtered = terms
        
        // Apply search filter
        if !searchText.isEmpty {
            let lowercaseSearch = searchText.lowercased()
            filtered = filtered.filter { term in
                term.latinName.lowercased().contains(lowercaseSearch) ||
                term.turkishName.lowercased().contains(lowercaseSearch) ||
                term.definition.lowercased().contains(lowercaseSearch) ||
                term.synonyms.contains { $0.lowercased().contains(lowercaseSearch) }
            }
        }
        
        // Apply sorting
        switch sortOption {
        case .alphabetical:
            filtered.sort { $0.latinName.lowercased() < $1.latinName.lowercased() }
        case .category:
            filtered.sort { $0.category.rawValue < $1.category.rawValue }
        case .recent:
            filtered.sort { $0.createdAt > $1.createdAt }
        case .bookmarked:
            filtered.sort { first, second in
                if first.isBookmarked == second.isBookmarked {
                    return first.latinName.lowercased() < second.latinName.lowercased()
                }
                return first.isBookmarked && !second.isBookmarked
            }
        }
        
        filteredTerms = filtered
    }
    
    func refresh() async {
        await loadTerms()
    }
    
    func clearSearch() {
        searchText = ""
    }
    
    var termCount: Int {
        filteredTerms.count
    }
    
    var totalTermCount: Int {
        terms.count
    }
    
    var isFiltered: Bool {
        !searchText.isEmpty || sortOption != .alphabetical
    }
    
    var categoryDescription: String {
        switch category {
        case .drug:
            return "Farmakoloji alanındaki ilaçlar, etken maddeler ve tedavi edici bileşenler"
        case .plant:
            return "Tıbbi ve farmakolojik özelliği olan bitki türleri ve fitoterapötik maddeler"
        case .vitamin:
            return "Vücudun normal fonksiyonları için gerekli olan vitamin türleri"
        case .mineral:
            return "Sağlık için gerekli mineral ve trace elementler"
        case .insect:
            return "Tıbbi amaçlarla kullanılan böcek türleri ve ürünleri"
        case .component:
            return "İlaç ve doğal ürünlerin kimyasal bileşenleri"
        case .disease:
            return "Hastalık isimleri ve tıbbi durumlar"
        case .anatomy:
            return "Anatomik yapılar ve organ sistemleri"
        }
    }
}
