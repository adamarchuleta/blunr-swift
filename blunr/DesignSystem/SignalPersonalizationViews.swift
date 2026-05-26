import SwiftUI

struct SignalConstellationHeader: View {
    let title: L10nKey
    let subtitle: L10nKey
    let systemImage: String
    let metricText: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(BlunrTheme.primaryGradient.opacity(0.95))
                        .frame(width: 54, height: 54)
                        .shadow(color: BlunrTheme.rubyBright.opacity(0.35), radius: 18)

                    Image(systemName: systemImage)
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(title)
                        .font(BlunrTheme.displayFont(34))
                        .foregroundStyle(BlunrTheme.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)

                    Text(subtitle)
                        .font(BlunrTheme.bodyFont(16))
                        .foregroundStyle(BlunrTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if let metricText {
                HStack(spacing: 10) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 14, weight: .semibold))
                    Text(verbatim: metricText)
                        .font(BlunrTheme.bodyFont(13, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .foregroundStyle(BlunrTheme.blush)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.07))
                )
                .overlay(
                    Capsule()
                        .stroke(BlunrTheme.blush.opacity(0.24), lineWidth: 1)
                )
            }
        }
        .padding(18)
        .background(
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                BlunrTheme.ruby.opacity(0.22),
                                Color.white.opacity(0.045),
                                Color.black.opacity(0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Circle()
                    .fill(BlunrTheme.blush.opacity(0.22))
                    .frame(width: 116, height: 116)
                    .blur(radius: 34)
                    .offset(x: 36, y: -46)

                SignalOrbitLines()
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    .frame(width: 210, height: 130)
                    .offset(x: 28, y: 24)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

struct SignalSection<Content: View>: View {
    let title: L10nKey
    let systemImage: String
    let count: Int
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(BlunrTheme.blush)
                    .frame(width: 34, height: 34)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.07))
                    )
                    .overlay(
                        Circle()
                            .stroke(BlunrTheme.blush.opacity(0.22), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(BlunrTheme.bodyFont(16, weight: .bold))
                        .foregroundStyle(BlunrTheme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(verbatim: "\(count)")
                        .font(BlunrTheme.bodyFont(12, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textMuted)
                }

                Spacer()
            }

            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.045))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.09), lineWidth: 1)
        )
    }
}

struct SignalTile: View {
    let title: L10nKey
    let systemImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Keyboard.dismiss()
            Haptics.selection()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: systemImage)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(isSelected ? .white : BlunrTheme.blush)
                        .frame(width: 34, height: 34)
                        .background(
                            Circle()
                                .fill(isSelected ? Color.white.opacity(0.18) : Color.white.opacity(0.065))
                        )

                    Spacer(minLength: 8)

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "plus.circle")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.white.opacity(0.94) : BlunrTheme.textMuted)
                }

                Text(title)
                    .font(BlunrTheme.bodyFont(14, weight: .bold))
                    .foregroundStyle(isSelected ? .white : BlunrTheme.textSecondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(13)
            .frame(minHeight: 104, alignment: .topLeading)
            .background(background)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: isSelected ? BlunrTheme.rubyBright.opacity(0.18) : .clear, radius: 16, y: 8)
        }
        .buttonStyle(.plain)
    }

    private var background: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(
                isSelected
                ? LinearGradient(
                    colors: [BlunrTheme.rubyBright.opacity(0.96), BlunrTheme.ruby.opacity(0.82)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                : LinearGradient(
                    colors: [Color.white.opacity(0.07), Color.white.opacity(0.035)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
}

struct SignalInputDeck<Content: View>: View {
    let title: L10nKey
    let systemImage: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(BlunrTheme.blush)

                Text(title)
                    .font(BlunrTheme.bodyFont(16, weight: .bold))
                    .foregroundStyle(BlunrTheme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.045))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.09), lineWidth: 1)
        )
    }
}

struct SignalOrbitLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(in: rect.insetBy(dx: 26, dy: 40))

        var angled = Path()
        angled.addEllipse(in: rect.insetBy(dx: 16, dy: 34))
        return path.union(angled.applying(CGAffineTransform(rotationAngle: -.pi / 10).translatedBy(x: -10, y: 18)))
    }
}

extension ProfileInterest {
    var signalIcon: String {
        switch self {
        case .hiking: return "figure.hiking"
        case .playingSports: return "sportscourt.fill"
        case .gym: return "dumbbell.fill"
        case .running: return "figure.run"
        case .yoga: return "figure.mind.and.body"
        case .travel: return "airplane.departure"
        case .cityBreaks: return "building.2.fill"
        case .cooking: return "fork.knife"
        case .dinnerDates: return "wineglass.fill"
        case .coffee: return "cup.and.saucer.fill"
        case .wine: return "wineglass"
        case .liveMusic: return "music.mic"
        case .concerts: return "ticket.fill"
        case .photography: return "camera.fill"
        case .art: return "paintpalette.fill"
        case .design: return "pencil.and.outline"
        case .fashion: return "tshirt.fill"
        case .films: return "film.fill"
        case .books: return "book.fill"
        case .weekendTrips: return "suitcase.rolling.fill"
        }
    }
}

extension FavoriteSport {
    var signalIcon: String {
        switch self {
        case .football: return "soccerball"
        case .tennis: return "tennis.racket"
        case .padel: return "figure.tennis"
        case .running: return "figure.run"
        case .golf: return "figure.golf"
        case .skiing: return "figure.skiing.downhill"
        case .hockey: return "hockey.puck.fill"
        case .basketball: return "basketball.fill"
        case .gym: return "dumbbell.fill"
        case .swimming: return "figure.pool.swim"
        }
    }
}

extension MusicGenre {
    var signalIcon: String {
        switch self {
        case .unspecified: return "waveform"
        case .pop: return "sparkles"
        case .hipHop: return "hifispeaker.2.fill"
        case .rnb: return "heart.fill"
        case .indie: return "guitars.fill"
        case .electronic: return "waveform.path"
        case .house: return "music.quarternote.3"
        case .rock: return "bolt.fill"
        case .jazz: return "music.note"
        case .classical: return "pianokeys"
        case .afrobeat: return "drum.fill"
        }
    }
}

extension EducationLevel {
    var signalIcon: String {
        switch self {
        case .unspecified: return "questionmark.circle"
        case .highSchool: return "graduationcap"
        case .vocational: return "hammer.fill"
        case .bachelor: return "building.columns.fill"
        case .master: return "medal.fill"
        case .phd: return "scroll.fill"
        }
    }
}
