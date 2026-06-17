import SwiftUI

private struct OnboardingPage: Identifiable {
    let id: Int
    let imageName: String
    let icon: String
    let title: String
    let subtitle: String

    static let all: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            imageName: "OnboardingTrack",
            icon: "figure.strengthtraining.traditional",
            title: "Track Your Records",
            subtitle: "Log exercises and personal bests manually. Every rep, run, and lift — in one place."
        ),
        OnboardingPage(
            id: 1,
            imageName: "OnboardingProgress",
            icon: "chart.xyaxis.line",
            title: "Visualize Progress",
            subtitle: "Charts, streaks, and stats show how far you've come and where you're heading."
        ),
        OnboardingPage(
            id: 2,
            imageName: "OnboardingAchieve",
            icon: "trophy.fill",
            title: "Reach Your Goals",
            subtitle: "Set targets, unlock achievements, and celebrate every new personal record."
        )
    ]
}

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var currentPage = 0

    private let pages = OnboardingPage.all

    var body: some View {
        ZStack {
            AppScreenBackground()

            VStack(spacing: 0) {
                header

                TabView(selection: $currentPage) {
                    ForEach(pages) { page in
                        OnboardingPageView(page: page)
                            .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: currentPage)

                footer
            }
        }
    }

    private var header: some View {
        HStack {
            Spacer()
            if currentPage < pages.count - 1 {
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppColors.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .frame(height: 44)
    }

    private var footer: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(pages) { page in
                    Capsule()
                        .fill(page.id == currentPage ? AppColors.accent : Color.white.opacity(0.2))
                        .frame(width: page.id == currentPage ? 24 : 8, height: 8)
                        .animation(.easeInOut(duration: 0.2), value: currentPage)
                }
            }

            Button {
                if currentPage < pages.count - 1 {
                    withAnimation { currentPage += 1 }
                    HapticService.lightImpact()
                } else {
                    completeOnboarding()
                }
            } label: {
                HStack(spacing: 8) {
                    Text(currentPage == pages.count - 1 ? "Get Started" : "Continue")
                        .fontWeight(.bold)
                    Image(systemName: currentPage == pages.count - 1 ? "arrow.right.circle.fill" : "arrow.right")
                }
                .font(.headline)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AppGradients.accentButton, in: Capsule())
                .shadow(color: AppColors.accent.opacity(0.35), radius: 5, x: 0, y: 3)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 36)
        .padding(.top, 8)
    }

    private func completeOnboarding() {
        HapticService.success()
        onFinish()
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 28) {
            ZStack(alignment: .bottomLeading) {
                Image(page.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 340)
                    .frame(maxWidth: .infinity)
                    .clipped()

                AppGradients.heroFade

                Image(systemName: page.icon)
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 48, height: 48)
                    .background {
                        Circle()
                            .fill(AppGradients.surfaceAccent)
                            .overlay { Circle().stroke(AppColors.accent.opacity(0.4), lineWidth: 1) }
                    }
                    .padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(AppGradients.edgeHighlight, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
            .padding(.horizontal, 20)

            VStack(spacing: 12) {
                Text(page.title)
                    .font(.title.bold())
                    .foregroundStyle(AppColors.text)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(.body)
                    .foregroundStyle(AppColors.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 8)
            }
            .padding(.horizontal, 24)

            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }
}

#Preview {
    OnboardingView(onFinish: {})
}
