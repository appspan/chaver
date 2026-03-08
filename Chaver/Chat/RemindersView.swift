import SwiftUI

struct RemindersView: View {
    @Environment(ReminderStore.self) private var reminderStore

    var body: some View {
        NavigationStack {
            Group {
                if reminderStore.reminders.isEmpty {
                    emptyState
                } else {
                    List(reminderStore.reminders) { candidate in
                        ReminderRow(candidate: candidate)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Reminders")
        }
    }

    private var emptyState: some View {
        Text("No reminders yet. They'll show up here automatically when you mention tasks in your recordings.")
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding()
    }
}

private struct ReminderRow: View {
    let candidate: ReminderCandidate

    private var isPast: Bool { candidate.fireDate < Date() }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(candidate.task)
                .foregroundStyle(isPast ? .secondary : .primary)
            Text(formattedFireDate)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private var formattedFireDate: String {
        let calendar = Calendar.current
        let timeStr = timeFormatter.string(from: candidate.fireDate)
        if calendar.isDateInToday(candidate.fireDate) {
            return "Today at \(timeStr)"
        } else if calendar.isDateInTomorrow(candidate.fireDate) {
            return "Tomorrow at \(timeStr)"
        } else {
            return "\(dateFormatter.string(from: candidate.fireDate)) at \(timeStr)"
        }
    }

    private var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f
    }

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }
}
