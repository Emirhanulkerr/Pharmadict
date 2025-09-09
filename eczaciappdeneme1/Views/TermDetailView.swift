//
//  TermDetailView.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

struct TermDetailView: View {
    let term: PharmacyTerm
    @Environment(\.diContainer) private var diContainer
    @StateObject private var viewModel: TermDetailViewModel
    
    init(term: PharmacyTerm) {
        self.term = term
        self._viewModel = StateObject(wrappedValue: DIContainer.shared.makeTermDetailViewModel(term: term))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header section
                headerSection
                
                // Main definition
                definitionSection
                
                // Etymology
                if viewModel.hasEtymology {
                    etymologySection
                }
                
                // Usage
                if viewModel.hasUsage {
                    usageSection
                }
                
                // Components
                if viewModel.hasComponents {
                    componentsSection
                }
                
                // Synonyms
                if viewModel.hasSynonyms {
                    synonymsSection
                }
                
                // Detailed medical information
                if viewModel.hasDetailedInformation {
                    medicalInfoSection
                }
                
                // Related terms
                if viewModel.hasRelatedTerms {
                    relatedTermsSection
                }
            }
            .padding()
        }
        .navigationTitle(term.latinName)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    viewModel.toggleBookmark()
                } label: {
                    Image(systemName: viewModel.isBookmarked ? "heart.fill" : "heart")
                        .foregroundColor(viewModel.isBookmarked ? .red : .gray)
                }
                
                Button {
                    viewModel.showShare()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            ShareSheet(activityItems: [viewModel.shareTermText()])
        }
        .alert("Hata", isPresented: $viewModel.showError) {
            Button("Tamam") {
                viewModel.clearError()
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: term.category.icon)
                    .font(.title)
                    .foregroundColor(colorForCategory(term.category))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(term.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(colorForCategory(term.category).opacity(0.1))
                        .cornerRadius(8)
                    
                    Text("Son güncelleme: \(formatDate(term.updatedAt))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if viewModel.isBookmarked {
                    Image(systemName: "heart.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(term.latinName)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text(term.turkishName)
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorForCategory(term.category).opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorForCategory(term.category).opacity(0.2), lineWidth: 1)
        )
    }
    
    private var definitionSection: some View {
        InfoSection(
            title: "Tanım",
            icon: "book.fill",
            color: .blue
        ) {
            Text(term.definition)
                .font(.body)
                .lineSpacing(4)
        }
    }
    
    private var etymologySection: some View {
        InfoSection(
            title: "Etimoloji",
            icon: "text.book.closed.fill",
            color: .purple
        ) {
            Text(term.etymology ?? "")
                .font(.body)
                .lineSpacing(4)
                .italic()
        }
    }
    
    private var usageSection: some View {
        InfoSection(
            title: "Kullanım",
            icon: "pills.fill",
            color: .green
        ) {
            Text(term.usage ?? "")
                .font(.body)
                .lineSpacing(4)
        }
    }
    
    private var componentsSection: some View {
        InfoSection(
            title: "Bileşenler",
            icon: "atom",
            color: .orange
        ) {
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(term.components, id: \.self) { component in
                    ComponentChip(text: component)
                }
            }
        }
    }
    
    private var synonymsSection: some View {
        InfoSection(
            title: "Eş Anlamlılar",
            icon: "quote.bubble.fill",
            color: .indigo
        ) {
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(term.synonyms, id: \.self) { synonym in
                    SynonymChip(text: synonym)
                }
            }
        }
    }
    
    private var medicalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let dosage = term.dosage {
                InfoSection(
                    title: "Doz",
                    icon: "scalemass.fill",
                    color: .cyan
                ) {
                    Text(dosage)
                        .font(.body)
                }
            }
            
            if let sideEffects = term.sideEffects, !sideEffects.isEmpty {
                InfoSection(
                    title: "Yan Etkiler",
                    icon: "exclamationmark.triangle.fill",
                    color: .red
                ) {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(sideEffects, id: \.self) { effect in
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                    .foregroundColor(.red)
                                Text(effect)
                                    .font(.body)
                                Spacer()
                            }
                        }
                    }
                }
            }
            
            if let contraindications = term.contraindications, !contraindications.isEmpty {
                InfoSection(
                    title: "Kontrendikasyonlar",
                    icon: "hand.raised.fill",
                    color: .red
                ) {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(contraindications, id: \.self) { contraindication in
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                    .foregroundColor(.red)
                                Text(contraindication)
                                    .font(.body)
                                Spacer()
                            }
                        }
                    }
                }
            }
            
            if let interactions = term.interactions, !interactions.isEmpty {
                InfoSection(
                    title: "İlaç Etkileşimleri",
                    icon: "arrow.triangle.2.circlepath",
                    color: .yellow
                ) {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(interactions, id: \.self) { interaction in
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                    .foregroundColor(.yellow)
                                Text(interaction)
                                    .font(.body)
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var relatedTermsSection: some View {
        InfoSection(
            title: "İlgili Terimler",
            icon: "link",
            color: .teal
        ) {
            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(viewModel.relatedTerms) { relatedTerm in
                        NavigationLink(destination: TermDetailView(term: relatedTerm)) {
                            RelatedTermRow(term: relatedTerm)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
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
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}

struct InfoSection<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            content
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

struct ComponentChip: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.orange.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
            )
    }
}

struct SynonymChip: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.indigo.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.indigo.opacity(0.3), lineWidth: 1)
            )
    }
}

struct RelatedTermRow: View {
    let term: PharmacyTerm
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: term.category.icon)
                .foregroundColor(.teal)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(term.latinName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(term.turkishName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text(term.category.rawValue)
                .font(.caption2)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.teal.opacity(0.1))
                .cornerRadius(4)
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.teal.opacity(0.05))
        )
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationView {
        TermDetailView(term: PharmacyTerm(
            latinName: "Acetylsalicylic acid",
            turkishName: "Asetilsalisilik asit",
            category: .drug,
            definition: "Ağrı kesici, ateş düşürücü ve anti-inflamatuar etki gösteren bir ilaç. Aspirin olarak da bilinir.",
            components: ["Salisilik asit", "Asetil grubu"],
            relatedTerms: ["Aspirin", "NSAID", "Salicylates"],
            etymology: "Latince acetyl (asetil) + salicylic (salisilik) kelimelerinden türetilmiştir.",
            usage: "Ağrı, ateş ve inflamasyonun tedavisinde kullanılır.",
            sideEffects: ["Mide irritasyonu", "Kanama riski"],
            dosage: "325-650 mg, 4-6 saatte bir",
            contraindications: ["Peptic ülser", "Kanama bozuklukları"],
            interactions: ["Warfarin", "Methotrexate"],
            synonyms: ["Aspirin", "ASA"]
        ))
    }
    .environment(\.diContainer, DIContainer.shared)
}
