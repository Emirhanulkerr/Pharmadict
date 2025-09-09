//
//  TermDetailViewModel.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation

@MainActor
class TermDetailViewModel: BaseViewModel {
    @Published var term: PharmacyTerm
    @Published var relatedTerms: [PharmacyTerm] = []
    @Published var isBookmarked: Bool = false
    @Published var showShareSheet: Bool = false
    
    private let pharmacyTermService: PharmacyTermServiceProtocol
    
    init(term: PharmacyTerm, pharmacyTermService: PharmacyTermServiceProtocol) {
        self.term = term
        self.pharmacyTermService = pharmacyTermService
        self.isBookmarked = term.isBookmarked
        super.init()
        loadRelatedTerms()
    }
    
    func loadRelatedTerms() {
        Task {
            await performAsyncOperation {
                let related = try await self.pharmacyTermService.getRelatedTerms(for: self.term)
                self.relatedTerms = Array(related.prefix(5)) // Limit to 5 related terms
            }
        }
    }
    
    func toggleBookmark() {
        Task {
            await performAsyncOperation {
                let newBookmarkStatus = try await self.pharmacyTermService.toggleBookmark(for: self.term.id)
                self.isBookmarked = newBookmarkStatus
                
                // Update the term's bookmark status
                self.term = PharmacyTerm(
                    id: self.term.id,
                    latinName: self.term.latinName,
                    turkishName: self.term.turkishName,
                    category: self.term.category,
                    definition: self.term.definition,
                    components: self.term.components,
                    relatedTerms: self.term.relatedTerms,
                    etymology: self.term.etymology,
                    usage: self.term.usage,
                    sideEffects: self.term.sideEffects,
                    dosage: self.term.dosage,
                    contraindications: self.term.contraindications,
                    interactions: self.term.interactions,
                    synonyms: self.term.synonyms,
                    isBookmarked: newBookmarkStatus,
                    createdAt: self.term.createdAt,
                    updatedAt: self.term.updatedAt
                )
            }
        }
    }
    
    func shareTermText() -> String {
        var shareText = """
        📚 \(term.latinName)
        🇹🇷 \(term.turkishName)
        📋 Kategori: \(term.category.rawValue)
        
        📖 Tanım:
        \(term.definition)
        """
        
        if !term.components.isEmpty {
            shareText += "\n\n🧪 Bileşenler:\n" + term.components.map { "• \($0)" }.joined(separator: "\n")
        }
        
        if let etymology = term.etymology {
            shareText += "\n\n📚 Etimoloji:\n\(etymology)"
        }
        
        if let usage = term.usage {
            shareText += "\n\n💊 Kullanım:\n\(usage)"
        }
        
        shareText += "\n\n📱 Pharmadict uygulamasından paylaşıldı"
        
        return shareText
    }
    
    func showShare() {
        showShareSheet = true
    }
    
    var hasDetailedInformation: Bool {
        term.sideEffects?.isEmpty == false ||
        term.dosage != nil ||
        term.contraindications?.isEmpty == false ||
        term.interactions?.isEmpty == false
    }
    
    var hasSynonyms: Bool {
        !term.synonyms.isEmpty
    }
    
    var hasComponents: Bool {
        !term.components.isEmpty
    }
    
    var hasRelatedTerms: Bool {
        !relatedTerms.isEmpty
    }
    
    var hasEtymology: Bool {
        term.etymology != nil && !term.etymology!.isEmpty
    }
    
    var hasUsage: Bool {
        term.usage != nil && !term.usage!.isEmpty
    }
}
