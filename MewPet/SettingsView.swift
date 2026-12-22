import SwiftUI
import PetCore
import PetShared

struct SettingsView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss
    @State private var nameDraft = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Котик") {
                    HStack {
                        Text("Имя")
                        Spacer()
                        TextField("Мотя", text: $nameDraft)
                            .multilineTextAlignment(.trailing)
                            .submitLabel(.done)
                            .onSubmit(saveName)
                    }
                    Button("Сохранить имя") {
                        saveName()
                    }
                    .disabled(nameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section("Фокус") {
                    Stepper(
                        value: Binding(
                            get: { engine.state.focusMinutes },
                            set: { engine.setFocusMinutes($0) }
                        ),
                        in: 5...90,
                        step: 5
                    ) {
                        settingRow(title: "Длина фокуса", value: "\(engine.state.focusMinutes) мин")
                    }
                    Stepper(
                        value: Binding(
                            get: { engine.state.breakMinutes },
                            set: { engine.setBreakMinutes($0) }
                        ),
                        in: 1...30,
                        step: 1
                    ) {
                        settingRow(title: "Длина перерыва", value: "\(engine.state.breakMinutes) мин")
                    }
                    Stepper(
                        value: Binding(
                            get: { engine.state.goalMinutes },
                            set: { engine.setGoalMinutes($0) }
                        ),
                        in: 30...480,
                        step: 15
                    ) {
                        settingRow(title: "Цель на день", value: PetFormat.hoursMinutes(engine.state.goalMinutes))
                    }
                }

                Section {
                    Toggle(
                        "Тихие часы (23:00–07:00)",
                        isOn: Binding(
                            get: { engine.state.quietHoursEnabled },
                            set: { engine.setQuietHours($0) }
                        )
                    )
                    Toggle(
                        "Вибрация",
                        isOn: Binding(
                            get: { engine.state.hapticsEnabled },
                            set: { engine.setHaptics($0) }
                        )
                    )
                } header: {
                    Text("Характер")
                } footer: {
                    Text("В тихие часы котик чаще спит и не играет.")
                }

                Section("Виджет, Пункт управления и экран блокировки") {
                    instructionRow(icon: "square.grid.2x2.fill", text: "Рабочий стол: зажми пустое место → «+» → «МяуПет» → выбери размер.")
                    instructionRow(icon: "lock.iphone", text: "Экран блокировки: зажми его → «Настроить» → добавь виджет «МяуПет».")
                    instructionRow(icon: "slider.horizontal.3", text: "Пункт управления (iOS 18): «+» → «Добавить элемент управления» → «МяуПет».")
                    instructionRow(icon: "timer", text: "Во время фокуса котик появляется в Dynamic Island и на экране блокировки. На экране блокировки можно поставить паузу или завершить таймер.")
                }

                Section("Данные") {
                    Text("Всё хранится только на этом устройстве.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.muted)
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        saveName()
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .preferredColorScheme(.light)
        .onAppear {
            nameDraft = engine.state.petName
        }
    }

    private func settingRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(AppTheme.muted)
        }
    }

    private func instructionRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(AppTheme.accent)
                .frame(width: 22)
            Text(text)
                .font(.footnote)
                .foregroundStyle(AppTheme.ink)
        }
    }

    private func saveName() {
        let trimmed = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if trimmed != engine.state.petName {
            engine.renamePet(trimmed)
        }
    }
}
