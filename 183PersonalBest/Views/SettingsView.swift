import SwiftUI
import StoreKit
import UIKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: ExerciseStore

    @AppStorage("personalbest.theme.mode") private var themeMode = "dark"

    @State private var showExporter = false
    @State private var showImporter = false
    @State private var showResetConfirmation = false
    @State private var backupDocument = BackupDocument()
    @State private var importMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        appearanceSection
                        backupSection
                        legalSection
                        dangerSection
                        appInfoSection
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Settings")
            .fileExporter(
                isPresented: $showExporter,
                document: backupDocument,
                contentType: .json,
                defaultFilename: "personalbest-backup"
            ) { _ in }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                handleImport(result)
            }
            .alert("Reset all data?", isPresented: $showResetConfirmation) {
                Button("Reset", role: .destructive) { store.resetAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all exercises and records.")
            }
            .alert("Import", isPresented: importAlertBinding) {
                Button("OK") { importMessage = nil }
            } message: {
                Text(importMessage ?? "")
            }
        }
    }

    private var importAlertBinding: Binding<Bool> {
        Binding(get: { importMessage != nil }, set: { if $0 == false { importMessage = nil } })
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Appearance", subtitle: "Customize the look")

            VStack(spacing: 8) {
                themeOption("dark", icon: "moon.fill", title: "Dark", subtitle: "Default theme")
                themeOption("light", icon: "sun.max.fill", title: "Light", subtitle: "Bright interface")
                themeOption("system", icon: "circle.lefthalf.filled", title: "System", subtitle: "Match device settings")
            }
        }
    }

    private func themeOption(_ mode: String, icon: String, title: String, subtitle: String) -> some View {
        Button {
            themeMode = mode
            HapticService.lightImpact()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 38, height: 38)
                    .background {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(AppGradients.surfaceAccent)
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(AppColors.text)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.secondary)
                }

                Spacer()

                Image(systemName: themeMode == mode ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(themeMode == mode ? AppColors.accent : AppColors.secondary.opacity(0.4))
            }
            .padding(14)
            .flatCard(
                cornerRadius: 16,
                accent: themeMode == mode,
                accentFill: themeMode == mode
            )
        }
        .buttonStyle(.plain)
    }

    private var backupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Backup", subtitle: "Export and import your data")

            Button { export() } label: {
                SettingsRowCell(
                    icon: "square.and.arrow.up.fill",
                    title: "Export as JSON",
                    subtitle: "\(store.exercises.count) exercises backed up",
                    showChevron: true
                )
            }
            .buttonStyle(.plain)

            Button { showImporter = true } label: {
                SettingsRowCell(
                    icon: "square.and.arrow.down.fill",
                    title: "Import from JSON",
                    subtitle: "Merge without duplicates",
                    showChevron: true
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var legalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Legal", subtitle: "Rate and policies")

            Button { rateApp() } label: {
                SettingsRowCell(
                    icon: "star.fill",
                    title: "Rate Us",
                    subtitle: "Enjoying the app? Leave a review",
                    showChevron: true
                )
            }
            .buttonStyle(.plain)

            Button { openPolicy(.privacyPolicy) } label: {
                SettingsRowCell(
                    icon: AppLinks.privacyPolicy.icon,
                    title: AppLinks.privacyPolicy.title,
                    subtitle: "How we handle your data",
                    showChevron: true
                )
            }
            .buttonStyle(.plain)

            Button { openPolicy(.termsOfUse) } label: {
                SettingsRowCell(
                    icon: AppLinks.termsOfUse.icon,
                    title: AppLinks.termsOfUse.title,
                    subtitle: "Terms and conditions",
                    showChevron: true
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var dangerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Danger Zone")

            Button { showResetConfirmation = true } label: {
                SettingsRowCell(
                    icon: "trash.fill",
                    title: "Reset all data",
                    subtitle: "Permanently delete everything",
                    tint: .red
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var appInfoSection: some View {
        GlassCard {
            HStack(spacing: 14) {
                Image(systemName: "info.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppColors.accent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Local storage only")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.text)
                    Text("All data is stored on your device. No cloud sync.")
                        .font(.caption)
                        .foregroundStyle(AppColors.secondary)
                }
                Spacer()
            }
        }
    }

    private func openPolicy(_ link: AppLinks) {
        if let url = URL(string: link.urlString) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func export() {
        do {
            backupDocument = BackupDocument(data: try store.exportData())
            showExporter = true
        } catch {
            importMessage = "Export failed."
        }
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            do {
                let imported = try store.importData(Data(contentsOf: url))
                importMessage = "Imported \(imported) exercises."
            } catch {
                importMessage = "Import failed. Please check JSON format."
            }
        case .failure:
            importMessage = "Import canceled."
        }
    }
}
