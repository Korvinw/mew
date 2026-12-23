import SwiftUI
import PetCore
import PetShared

struct SettingsView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss
    @State private var nameDraft = ""

    private var look: CatLook { engine.state.look }

    var body: some View {
        NavigationStack {
            Form {
                Section("Имя") {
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

                Section("Внешность") {
                    HStack(alignment: .center, spacing: 12) {
                        ZStack {
                            if CatArt.has(engine.state.scene.assetName) {
                                Image(engine.state.scene.assetName)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                AppTheme.accentSoft
                            }
                            LinearGradient(colors: [.clear, .black.opacity(0.35)], startPoint: .center, endPoint: .bottom)
                            CatArtView(pose: "sit", look: look)
                                .frame(width: 74, height: 74)
                        }
                        .frame(width: 92, height: 92)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(engine.state.petName)
                                .font(.headline)
                            Text("\(look.gender.noun), \(look.coat.title.lowercased())")
                                .font(.caption)
                                .foregroundStyle(AppTheme.muted)
                            Text("Так котик выглядит в комнате и в виджете.")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.muted)
                        }
                    }
                    .padding(.vertical, 4)

                    Picker(
                        "Пол",
                        selection: Binding(
                            get: { engine.state.look.gender },
                            set: { engine.setGender($0) }
                        )
                    ) {
                        ForEach(CatGender.allCases, id: \.self) { gender in
                            Text(gender.title).tag(gender)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Окрас")
                            Spacer()
                            Text(look.coat.title)
                                .foregroundStyle(AppTheme.muted)
                        }
                        HStack(spacing: 10) {
                            ForEach(CatCoat.allCases, id: \.self) { coat in
                                Button {
                                    engine.setCoat(coat)
                                } label: {
                                    ZStack {
                                        Circle().fill(Color(hex: coat.furHex))
                                        Circle()
                                            .fill(Color(hex: coat.stripeHex))
                                            .frame(width: 14, height: 7)
                                            .offset(y: -9)
                                        if look.coat == coat {
                                            Circle().stroke(AppTheme.accent, lineWidth: 3)
                                        } else {
                                            Circle().stroke(AppTheme.ink.opacity(0.14), lineWidth: 1)
                                        }
                                    }
                                    .frame(width: 38, height: 38)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(coat.title)
                            }
                        }
                    }
                    .padding(.vertical, 2)

                    Picker(
                        "Одежда",
                        selection: Binding(
                            get: { engine.state.look.outfit },
                            set: { engine.setOutfit($0) }
                        )
                    ) {
                        ForEach(CatOutfit.allCases, id: \.self) { outfit in
                            Text(outfit.title).tag(outfit)
                        }
                    }

                    Picker(
                        "Голова",
                        selection: Binding(
                            get: { engine.state.look.headwear },
                            set: { engine.setHeadwear($0) }
                        )
                    ) {
                        ForEach(CatHeadwear.allCases, id: \.self) { headwear in
                            Text(headwear.title).tag(headwear)
                        }
                    }

                    Picker(
                        "Очки",
                        selection: Binding(
                            get: { engine.state.look.eyewear },
                            set: { engine.setEyewear($0) }
                        )
                    ) {
                        ForEach(CatEyewear.allCases, id: \.self) { eyewear in
                            Text(eyewear.title).tag(eyewear)
                        }
                    }
                }

                Section("Сцена") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(PetScene.allCases, id: \.self) { scene in
                                sceneCard(scene)
                            }
                        }
                        .padding(.vertical, 4)
                    }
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
                    instructionRow(icon: "timer", text: "Во время фокуса котик появляется в Dynamic Island и на экране блокировки.")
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

    private func sceneCard(_ scene: PetScene) -> some View {
        let selected = engine.state.scene == scene
        return Button {
            engine.setScene(scene)
        } label: {
            ZStack(alignment: .bottomLeading) {
                if CatArt.has(scene.assetName) {
                    Image(scene.assetName)
                        .resizable()
                        .scaledToFill()
                } else {
                    scene.accent.opacity(0.4)
                }
                LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                Text(scene.title)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .padding(.bottom, 5)
            }
            .frame(width: 108, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(selected ? AppTheme.accent : AppTheme.ink.opacity(0.08), lineWidth: selected ? 2.5 : 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(scene.title)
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
