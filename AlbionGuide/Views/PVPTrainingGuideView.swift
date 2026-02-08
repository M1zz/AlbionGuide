import SwiftUI

struct PVPTrainingGuideView: View {
    @EnvironmentObject private var storage: LocalStorageService

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    headerSection
                    progressOverview
                    phasesSection
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("PVP 훈련 가이드")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.system(size: 44))
                .foregroundStyle(.orange)

            Text("전장의 지배자가 되어라")
                .font(.title2)
                .fontWeight(.bold)

            Text("초보에서 고수까지, 단계별 PVP 훈련 프로그램")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
        .padding(.horizontal)
    }

    // MARK: - Progress Overview

    private var progressOverview: some View {
        let totalSteps = PVPTrainingData.phases.flatMap(\.steps).count
        let completedCount = storage.completedTrainingSteps.count
        let progress = totalSteps > 0 ? Double(completedCount) / Double(totalSteps) : 0

        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("전체 진행률")
                        .font(.headline)
                    Text("\(completedCount) / \(totalSteps) 완료")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.orange)
            }

            ProgressView(value: progress)
                .tint(.orange)
                .scaleEffect(y: 2)

            if completedCount == totalSteps && totalSteps > 0 {
                Label("축하합니다! 모든 훈련을 완료했습니다!", systemImage: "trophy.fill")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.orange)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .padding(.bottom, 16)
    }

    // MARK: - Phases

    private var phasesSection: some View {
        VStack(spacing: 16) {
            ForEach(PVPTrainingData.phases) { phase in
                NavigationLink {
                    PhaseDetailView(phase: phase)
                } label: {
                    PhaseCardView(phase: phase)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 24)
    }
}

// MARK: - Phase Card

struct PhaseCardView: View {
    @EnvironmentObject private var storage: LocalStorageService
    let phase: PVPTrainingPhase

    private var completedCount: Int {
        phase.steps.filter { storage.isTrainingStepCompleted($0.id) }.count
    }

    private var phaseColor: Color {
        switch phase.color {
        case "green": return .green
        case "blue": return .blue
        case "purple": return .purple
        case "red": return .red
        case "orange": return .orange
        default: return .gray
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: phase.icon)
                    .font(.title2)
                    .foregroundStyle(phaseColor)
                    .frame(width: 40, height: 40)
                    .background(phaseColor.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    Text("PHASE \(phase.phase)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(phaseColor)

                    Text(phase.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(completedCount)/\(phase.steps.count)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(completedCount == phase.steps.count ? .green : .secondary)

                    if completedCount == phase.steps.count {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Text(phase.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            ProgressView(value: Double(completedCount), total: Double(phase.steps.count))
                .tint(phaseColor)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Phase Detail View

struct PhaseDetailView: View {
    @EnvironmentObject private var storage: LocalStorageService
    let phase: PVPTrainingPhase

    private var phaseColor: Color {
        switch phase.color {
        case "green": return .green
        case "blue": return .blue
        case "purple": return .purple
        case "red": return .red
        case "orange": return .orange
        default: return .gray
        }
    }

    private var totalHours: Int {
        phase.steps.reduce(0) { $0 + $1.estimatedHours }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Phase Header
                VStack(spacing: 8) {
                    Image(systemName: phase.icon)
                        .font(.system(size: 36))
                        .foregroundStyle(phaseColor)

                    Text("PHASE \(phase.phase)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(phaseColor)

                    Text(phase.title)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(phase.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Text("예상 소요: 약 \(totalHours)시간")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color(.tertiarySystemBackground))
                        .clipShape(Capsule())
                }
                .padding(.vertical, 16)

                // Steps
                ForEach(Array(phase.steps.enumerated()), id: \.element.id) { index, step in
                    TrainingStepCard(step: step, stepNumber: index + 1, color: phaseColor)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(phase.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Training Step Card

struct TrainingStepCard: View {
    @EnvironmentObject private var storage: LocalStorageService
    let step: PVPTrainingStep
    let stepNumber: Int
    let color: Color
    @State private var isExpanded = false

    private var isCompleted: Bool {
        storage.isTrainingStepCompleted(step.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header - always visible
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    // Step number / completion
                    ZStack {
                        Circle()
                            .fill(isCompleted ? Color.green : color.opacity(0.15))
                            .frame(width: 32, height: 32)

                        if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        } else {
                            Text("\(stepNumber)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(color)
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)

                        HStack(spacing: 8) {
                            Label("~\(step.estimatedHours)h", systemImage: "clock")
                                .font(.caption2)
                                .foregroundStyle(.secondary)

                            if isCompleted {
                                Text("완료")
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.green)
                            }
                        }
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding()

            if isExpanded {
                Divider()
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 16) {
                    // Description
                    Text(step.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    // Details
                    VStack(alignment: .leading, spacing: 8) {
                        Label("훈련 내용", systemImage: "list.bullet")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(color)

                        ForEach(step.details, id: \.self) { detail in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "arrowtriangle.right.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(color)
                                    .padding(.top, 5)

                                Text(detail)
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                            }
                        }
                    }

                    // Tips
                    VStack(alignment: .leading, spacing: 8) {
                        Label("고수 TIP", systemImage: "lightbulb.fill")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.orange)

                        ForEach(step.tips, id: \.self) { tip in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(.orange)
                                    .padding(.top, 5)

                                Text(tip)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    // Complete button
                    Button {
                        withAnimation {
                            storage.toggleTrainingStep(step.id)
                        }
                    } label: {
                        HStack {
                            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                            Text(isCompleted ? "완료됨 - 탭하여 취소" : "이 단계를 완료로 표시")
                                .fontWeight(.medium)
                        }
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(isCompleted ? Color.green.opacity(0.15) : color.opacity(0.15))
                        .foregroundStyle(isCompleted ? .green : color)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding()
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    PVPTrainingGuideView()
        .environmentObject(LocalStorageService.shared)
}
