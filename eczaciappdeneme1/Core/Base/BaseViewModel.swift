//
//  BaseViewModel.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import Foundation
import Combine

/// Base ViewModel protocol that all ViewModels should conform to
protocol ViewModelProtocol: ObservableObject {
    var isLoading: Bool { get set }
    var errorMessage: String? { get set }
    var showError: Bool { get set }
    
    func setLoading(_ loading: Bool)
    func setError(_ error: Error?)
    func clearError()
}

/// Base ViewModel class with common functionality for the pharmacy dictionary app
@MainActor
class BaseViewModel: ObservableObject, ViewModelProtocol {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupErrorHandling()
    }
    
    private func setupErrorHandling() {
        $errorMessage
            .map { $0 != nil }
            .assign(to: \.showError, on: self)
            .store(in: &cancellables)
    }
    
    func setLoading(_ loading: Bool) {
        isLoading = loading
    }
    
    func setError(_ error: Error?) {
        if let error = error {
            errorMessage = error.localizedDescription
        } else {
            errorMessage = nil
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    /// Helper method to handle async operations with loading states
    func performAsyncOperation<T>(_ operation: @escaping () async throws -> T) async -> T? {
        setLoading(true)
        clearError()
        
        do {
            let result = try await operation()
            setLoading(false)
            return result
        } catch {
            setError(error)
            setLoading(false)
            return nil
        }
    }
}
