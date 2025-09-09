//
//  CategoriesView.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

struct CategoriesView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(TermCategory.allCases, id: \.self) { category in
                        NavigationLink(destination: CategoryDetailView(category: category)) {
                            CategoryCardLarge(category: category)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding()
            }
            .navigationTitle("Kategoriler")
        }
    }
}

struct CategoryCardLarge: View {
    let category: TermCategory
    @State private var termCount: Int = 0
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: category.icon)
                .font(.system(size: 40))
                .foregroundColor(colorForCategory(category))
            
            VStack(spacing: 8) {
                Text(category.rawValue)
                    .font(.headline)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text(categoryDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                
                if termCount > 0 {
                    Text("\(termCount) terim")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(colorForCategory(category).opacity(0.2))
                        .cornerRadius(8)
                }
            }
        }
        .frame(height: 180)
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(colorForCategory(category).opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(colorForCategory(category).opacity(0.3), lineWidth: 2)
        )
        .task {
            await loadTermCount()
        }
    }
    
    private func loadTermCount() async {
        do {
            let terms = try await DIContainer.shared.pharmacyTermService.getTermsByCategory(category)
            await MainActor.run {
                termCount = terms.count
            }
        } catch {
            // Handle error silently for now
        }
    }
    
    private var categoryDescription: String {
        switch category {
        case .drug:
            return "İlaçlar ve farmakolojik maddeler"
        case .plant:
            return "Tıbbi bitkiler ve fitoterapötik ürünler"
        case .vitamin:
            return "Vitaminler ve suda/yağda çözünen vitaminler"
        case .mineral:
            return "Mineraller ve eser elementler"
        case .insect:
            return "Böcek kaynaklı tıbbi ürünler"
        case .component:
            return "Kimyasal bileşenler ve aktif maddeler"
        case .disease:
            return "Hastalık isimleri ve tıbbi durumlar"
        case .anatomy:
            return "Anatomik yapılar ve organlar"
        }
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

struct CategoryDetailView: View {
    let category: TermCategory
    @Environment(\.diContainer) private var diContainer
    @StateObject private var viewModel: CategoryViewModel
    
    init(category: TermCategory) {
        self.category = category
        self._viewModel = StateObject(wrappedValue: DIContainer.shared.makeCategoryViewModel(category: category))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search and filter section
            searchSection
            
            // Content
            contentSection
        }
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.large)
        .refreshable {
            await viewModel.refresh()
        }
    }
    
    private var searchSection: some View {
        VStack(spacing: 12) {
            // Description
            Text(viewModel.categoryDescription)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Bu kategoride ara...", text: $viewModel.searchText)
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
            
            // Sort options
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(TermFilter.SortOption.allCases, id: \.self) { option in
                        Button {
                            viewModel.sortOption = option
                        } label: {
                            Text(option.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(viewModel.sortOption == option ? Color.blue : Color.gray.opacity(0.1))
                                )
                                .foregroundColor(viewModel.sortOption == option ? .white : .primary)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(Color.gray.opacity(0.05))
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Results header
            HStack {
                Text("\(viewModel.termCount) / \(viewModel.totalTermCount) terim")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            // Terms list
            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView("Yükleniyor...")
                    Spacer()
                }
                .frame(maxHeight: .infinity)
            } else if viewModel.filteredTerms.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: category.icon)
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text(viewModel.isFiltered ? "Sonuç Bulunamadı" : "Henüz Terim Yok")
                        .font(.title2)
                        .fontWeight(.medium)
                    
                    Text(viewModel.isFiltered ? 
                         "Arama kriterlerinize uygun terim bulunamadı." : 
                         "Bu kategoride henüz terim bulunmuyor.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.filteredTerms) { term in
                        NavigationLink(destination: TermDetailView(term: term)) {
                            CategoryTermRow(term: term)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
    }
}

struct CategoryTermRow: View {
    let term: PharmacyTerm
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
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
                    if term.isBookmarked {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    if !term.components.isEmpty {
                        Text("\(term.components.count) bileşen")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            Text(term.definition)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            if !term.synonyms.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(Array(term.synonyms.prefix(3)), id: \.self) { synonym in
                            Text(synonym)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    CategoriesView()
        .environment(\.diContainer, DIContainer.shared)
}

#Preview {
    CategoryDetailView(category: .drug)
        .environment(\.diContainer, DIContainer.shared)
}
