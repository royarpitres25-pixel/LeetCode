import SwiftUI

struct GlossaryView: View {
    @State private var query = ""

    private var filteredTerms: [GlossaryTerm] {
        guard !query.isEmpty else { return Curriculum.glossary }
        return Curriculum.glossary.filter {
            $0.term.localizedCaseInsensitiveContains(query) ||
            $0.definition.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredTerms) { term in
                VStack(alignment: .leading, spacing: 4) {
                    Text(term.term)
                        .font(.headline)
                    Text(term.definition)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("Glossary")
            .searchable(text: $query, prompt: "Search AI terms")
        }
    }
}

#Preview {
    GlossaryView()
}
