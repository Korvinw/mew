import SwiftUI
import PetCore
import PetShared

struct TasksScreen: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenTitle(title: "Задачи", subtitle: "Фокус, пока идёт таймер, котик работает рядом")
                TimerCardView()
                TasksCardView()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 120)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct TasksCardView: View {
    @Environment(PetEngine.self) private var engine
    @State private var draft = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "checklist")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Mew.orange)
                Text("Список дел")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(Mew.ink)
                Spacer()
                Text("\(engine.todayTasksDone) готово сегодня")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Mew.muted)
            }

            HStack(spacing: 8) {
                TextField("Что делаем?", text: $draft)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14, weight: .medium))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(Mew.bg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .submitLabel(.done)
                    .onSubmit(addTask)
                Button(action: addTask) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(
                            canAdd ? AnyShapeStyle(Mew.orangeGradient) : AnyShapeStyle(Mew.orange.opacity(0.35)),
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
                .disabled(!canAdd)
                .accessibilityLabel("Добавить задачу")
            }

            if engine.visibleTasks.isEmpty {
                Text("Пока пусто. Напиши первое дело — и котик поможет его закрыть.")
                    .font(.system(size: 13))
                    .foregroundStyle(Mew.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(spacing: 8) {
                    ForEach(engine.visibleTasks) { task in
                        TaskRow(task: task, isSelected: engine.state.selectedTaskID == task.id && !task.isDone)
                    }
                }
            }
        }
        .mewCard(padding: 16)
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
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(task.isDone ? Mew.green : Mew.orange.opacity(0.75))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isDone ? "Вернуть задачу" : "Выполнить задачу")

            Button {
                engine.selectTask(task.id)
            } label: {
                HStack(spacing: 5) {
                    Text(task.title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(task.isDone ? Mew.muted : Mew.ink)
                        .strikethrough(task.isDone)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    if isSelected {
                        Image(systemName: "target")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Mew.orange)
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
                        .font(.system(size: 21))
                        .foregroundStyle(engine.state.timer == nil ? Mew.orange : Mew.muted.opacity(0.4))
                }
                .buttonStyle(.plain)
                .disabled(engine.state.timer != nil)
                .accessibilityLabel("Запустить фокус на задаче")
            }

            Button {
                engine.deleteTask(task.id)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Mew.muted.opacity(0.7))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Удалить задачу")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            isSelected ? Mew.orangeSoft.opacity(0.75) : Mew.bg,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }
}
