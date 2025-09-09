//
//  PharmacyTerm.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation

/// Category of pharmacy terms
enum TermCategory: String, CaseIterable, Codable {
    case drug = "İlaçlar"
    case plant = "Bitkiler"
    case vitamin = "Vitaminler"
    case mineral = "Mineraller"
    case insect = "Böcekler"
    case component = "Bileşenler"
    case disease = "Hastalıklar"
    case anatomy = "Anatomi"
    
    var icon: String {
        switch self {
        case .drug: return "pills.fill"
        case .plant: return "leaf.fill"
        case .vitamin: return "capsule.fill"
        case .mineral: return "cube.fill"
        case .insect: return "ant.fill"
        case .component: return "atom"
        case .disease: return "cross.case.fill"
        case .anatomy: return "figure.stand"
        }
    }
    
    var color: String {
        switch self {
        case .drug: return "blue"
        case .plant: return "green"
        case .vitamin: return "orange"
        case .mineral: return "purple"
        case .insect: return "brown"
        case .component: return "red"
        case .disease: return "pink"
        case .anatomy: return "indigo"
        }
    }
}

/// Main model for pharmacy terms
struct PharmacyTerm: Identifiable, Codable, Hashable {
    let id: UUID
    let latinName: String
    let turkishName: String
    let category: TermCategory
    let definition: String
    let components: [String]
    let relatedTerms: [String]
    let etymology: String?
    let usage: String?
    let sideEffects: [String]?
    let dosage: String?
    let contraindications: [String]?
    let interactions: [String]?
    let synonyms: [String]
    let isBookmarked: Bool
    let createdAt: Date
    let updatedAt: Date
    
    init(
        id: UUID = UUID(),
        latinName: String,
        turkishName: String,
        category: TermCategory,
        definition: String,
        components: [String] = [],
        relatedTerms: [String] = [],
        etymology: String? = nil,
        usage: String? = nil,
        sideEffects: [String]? = nil,
        dosage: String? = nil,
        contraindications: [String]? = nil,
        interactions: [String]? = nil,
        synonyms: [String] = [],
        isBookmarked: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.latinName = latinName
        self.turkishName = turkishName
        self.category = category
        self.definition = definition
        self.components = components
        self.relatedTerms = relatedTerms
        self.etymology = etymology
        self.usage = usage
        self.sideEffects = sideEffects
        self.dosage = dosage
        self.contraindications = contraindications
        self.interactions = interactions
        self.synonyms = synonyms
        self.isBookmarked = isBookmarked
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/// Search result model
struct SearchResult: Identifiable {
    let id = UUID()
    let term: PharmacyTerm
    let matchType: MatchType
    let highlightedText: String
    
    enum MatchType {
        case exact
        case partial
        case synonym
        case component
        case relatedTerm
    }
}

/// Filter options for searching terms
struct TermFilter {
    var categories: Set<TermCategory>
    var searchText: String
    var onlyBookmarked: Bool
    var sortBy: SortOption
    
    enum SortOption: String, CaseIterable {
        case alphabetical = "Alfabetik"
        case category = "Kategoriye Göre"
        case recent = "Son Eklenenler"
        case bookmarked = "Favoriler"
    }
    
    init(
        categories: Set<TermCategory> = Set(TermCategory.allCases),
        searchText: String = "",
        onlyBookmarked: Bool = false,
        sortBy: SortOption = .alphabetical
    ) {
        self.categories = categories
        self.searchText = searchText
        self.onlyBookmarked = onlyBookmarked
        self.sortBy = sortBy
    }
}
