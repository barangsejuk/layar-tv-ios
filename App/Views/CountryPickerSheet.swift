import SwiftUI

struct CountryPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore

    @State private var searchText: String = ""

    private var filteredCountries: [CountryItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if query.isEmpty {
            return channelStore.availableCountries
        }
        return channelStore.availableCountries.filter {
            $0.name.lowercased().contains(query) || $0.code.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredCountries) { country in
                    Button {
                        let selectedCode = country.code
                        dismiss()
                        Task {
                            await channelStore.selectCountry(selectedCode)
                        }
                    } label: {
                        HStack(spacing: DesignTokens.Spacing.md) {
                            Text(country.flag)
                                .font(.system(size: 22))
                            Text(country.name)
                                .font(DesignTokens.Typography.body.weight(.medium))
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Text(country.code.uppercased())
                                .font(DesignTokens.Typography.indexMono)
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                            if channelStore.selectedSource.countryCodeIfAny == country.code {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(DesignTokens.Colors.tallyVermilion)
                            }
                        }
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                    }
                    .listRowBackground(DesignTokens.Colors.surface(colorScheme))
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignTokens.Colors.canvas(colorScheme))
            .searchable(text: $searchText, prompt: "Search countries")
            .navigationTitle("All Countries")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}
