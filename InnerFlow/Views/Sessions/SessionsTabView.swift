import SwiftUI

struct SessionsTabView: View {
    @Environment(DataService.self) private var dataService
    @Namespace private var namespace

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(dataService.sessions) { preset in
                        NavigationLink(value: preset) {
                            SessionCardView(preset: preset)
                        }
                        .matchedTransitionSource(id: preset.id, in: namespace)
                        .buttonStyle(.plain)
                    }
                }
                .padding([.horizontal, .bottom])
                .padding(.top, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Sessions")
            .navigationDestination(for: SessionPreset.self) { preset in
                SessionDetailView(preset: preset)
                    .navigationTransition(.zoom(sourceID: preset.id, in: namespace))
            }
            .appearanceToolbar()
        }
    }
}

private struct SessionCardView: View {
    let preset: SessionPreset

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text(preset.name)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(preset.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 16) {
                    Label("\(preset.exerciseCount) exercises", systemImage: "list.bullet")
                    Label(preset.totalDuration.formattedDuration, systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.top, 2)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}
