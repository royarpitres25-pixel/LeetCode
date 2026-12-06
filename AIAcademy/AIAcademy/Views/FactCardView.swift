import SwiftUI

struct FactCardView: View {
    let fact: FactCard
    let index: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Fact \(index + 1) of \(total)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(fact.text)
                .font(.title3)
                .fontWeight(.medium)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.secondarySystemBackground))
        )
        .padding(.horizontal)
    }
}

#Preview {
    FactCardView(fact: Curriculum.levels[0].facts[0], index: 0, total: 6)
}
