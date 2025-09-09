//
//  DIContainer.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation

/// Dependency injection container for managing app dependencies
@MainActor
class DIContainer: ObservableObject {
    static let shared = DIContainer()
    
    // Services
    private lazy var _pharmacyTermService: PharmacyTermServiceProtocol = PharmacyTermService()
    
    private init() {}
    
    // MARK: - Service Getters
    
    var pharmacyTermService: PharmacyTermServiceProtocol {
        return _pharmacyTermService
    }
    
    // MARK: - ViewModel Factories
    
    func makeHomeViewModel() -> HomeViewModel {
        return HomeViewModel(pharmacyTermService: pharmacyTermService)
    }
    
    func makeCategoryViewModel(category: TermCategory) -> CategoryViewModel {
        return CategoryViewModel(category: category, pharmacyTermService: pharmacyTermService)
    }
    
    func makeSearchViewModel() -> SearchViewModel {
        return SearchViewModel(pharmacyTermService: pharmacyTermService)
    }
    
    func makeTermDetailViewModel(term: PharmacyTerm) -> TermDetailViewModel {
        return TermDetailViewModel(term: term, pharmacyTermService: pharmacyTermService)
    }
    
    func makeBookmarksViewModel() -> BookmarksViewModel {
        return BookmarksViewModel(pharmacyTermService: pharmacyTermService)
    }
}

/// Environment key for dependency injection
struct DIContainerKey: EnvironmentKey {
    static let defaultValue = DIContainer.shared
}

import SwiftUI

extension EnvironmentValues {
    var diContainer: DIContainer {
        get { self[DIContainerKey.self] }
        set { self[DIContainerKey.self] = newValue }
    }
}
