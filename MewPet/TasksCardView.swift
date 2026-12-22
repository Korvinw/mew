import SwiftUI
import PetCore
import PetShared

struct TasksCardView: View {
    @Environment(PetEngine.self) private var engine
    @State private var draft = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Задачи", systemImage: "checklist")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                Spacer()
                Text("\(engine.todayTasksDone) готово сегодня")
                    .font(.caption)
                    .foregroundStyle(AppTheme.muted)
            }

            HStack(spacing: 8) {
                TextField("Что делаем?", text: $draft)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(AppTheme.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .submitLabel(.done)
                    .onSubmit(addTask)
                Button(action: addTask) {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(
                            canAdd ? AppTheme.accent : AppTheme.accent.opacity(0.4),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
                .disabled(!canAdd)
                .accessibilityLabel("Добавить задачу")
            }

            if engine.visibleTasks.isEmpty {
                Text("Добавь задачу и запусти фокус. Котик сядет работать рядом.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(spacing: 8) {
                    ForEach(engine.visibleTasks) { task in
                        TaskRow(task: task, isSelected: engine.state.selectedTaskID == task.id && !task.isDone)
                    }
                }
            }
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppTheme.ink.opacity(0.06), lineWidth: 1)
        )
    }

    private var canAdd: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func addTask() {
        guard canAdd else { return }
        engine.addTask(title: draft)
        draft = ""
    }
}

struct TaskRow: View {
    @Environment(PetEngine.self) private var engine
    let task: TaskItem
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 10) {
            Button {
                engine.toggleTask(task.id)
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isDone ? AppTheme.green : AppTheme.muted.opacity(0.6))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isDone ? "Вернуть задачу" : "Выполнить задачу")

            Button {
                engine.selectTask(task.id)
            } label: {
                HStack(spacing: 4) {
                    Text(task.title)
                        .font(.subheadline)
                        .foregroundStyle(task.isDone ? AppTheme.muted : AppTheme.ink)
                        .strikethrough(task.isDone)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    if isSelected {
                        Image(systemName: "target")
                            .font(.caption)
                            .foregroundStyle(AppTheme.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(task.isDone)
            .accessibilityLabel(isSelected ? "Выбранная задача: \(task.title)" : task.title)

            if !task.isDone {
                Button {
                    engine.startFocus(taskID: task.id)
                } label: {
                    Image(systemName: "play.circle.fill")
                        .font(.title3)
                        .foregroundStyle(engine.state.timer == nil ? AppTheme.accent : AppTheme.muted.opacity(0.4))
                }
                .buttonStyle(.plain)
                .disabled(engine.state.timer != nil)
                .accessibilityLabel("Запустить фокус на задаче")
            }

            Button {
                engine.deleteTask(task.id)
            } label: {
                Image(systemName: "trash")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.muted.opacity(0.7))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Удалить задачу")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            isSelected ? AppTheme.accentSoft.opacity(0.7) : AppTheme.background,
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
    }
}
