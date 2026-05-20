import SwiftUI

struct LanguageToggle: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Picker("", selection: Binding(
            get: { appState.appLanguage },
            set: { appState.updateAppLanguage($0) }
        )) {
            ForEach(AppLanguage.allCases) { language in
                Text(language.titleKey)
                    .tag(language)
            }
        }
        .pickerStyle(.segmented)
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.28))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        LanguageToggle()
            .padding()
    }
    .environmentObject(AppState())
}
