import SwiftUI
import UniformTypeIdentifiers

// MARK: - Цвета темы
extension Color {
    static let bgDark = Color(red: 0.05, green: 0.07, blue: 0.10)
    static let cardDark = Color(red: 0.09, green: 0.11, blue: 0.15)
    static let accentGreen = Color(red: 0.20, green: 0.85, blue: 0.55)
    static let textGray = Color(red: 0.55, green: 0.60, blue: 0.65)
}

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var ipaPath: String = ""
    @State private var status: String = "Готово к работе"
    @State private var showPicker = false
    @State private var isChecking = false
    @State private var showTelegramAlert = false

    // Настройки
    @State private var useCertificate = false
    @State private var winterEvent = true
    @State private var proMotion = true
    @State private var renderScale = "100% (Нативное)"
    @State private var ramMode = "Авто (Реком.)"
    @State private var selectedLang = "Русский"

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            SnowfallView()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                TopBar(showTelegramAlert: $showTelegramAlert)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                TabView(selection: $selectedTab) {
                    HomeTab(
                        status: status,
                        ipaPath: ipaPath,
                        isChecking: isChecking,
                        onPick: { showPicker = true },
                        onCheck: checkIPA,
                        onVersion: showVersion
                    )
                    .tag(0)

                    ControlTab(ipaPath: ipaPath, status: status)
                        .tag(1)

                    AddonsTab()
                        .tag(2)

                    ProfileTab()
                        .tag(3)

                    SettingsTab(
                        useCertificate: $useCertificate,
                        winterEvent: $winterEvent,
                        proMotion: $proMotion,
                        renderScale: $renderScale,
                        ramMode: $ramMode,
                        selectedLang: $selectedLang
                    )
                    .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                CustomTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showPicker) {
            DocumentPicker { url in
                ipaPath = url.path
                status = "IPA выбран: \(url.lastPathComponent)"
            }
        }
        .alert("Telegram", isPresented: $showTelegramAlert) {
            Button("Открыть @meda898") {
                if let url = URL(string: "https://t.me/meda898") {
                    UIApplication.shared.open(url)
                }
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Перейти в Telegram к @meda898?")
        }
    }

    func checkIPA() {
        isChecking = true
        status = "Проверяю..."
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let valid = ipaPath.withCString { is_valid_ipa($0) }
            status = valid ? "✅ IPA валиден" : "❌ IPA невалиден"
            isChecking = false
        }
    }

    func showVersion() {
        let ptr = core_version()
        let version = String(cString: ptr!)
        free_string(ptr)
        status = "Ядро: \(version)"
    }
}

// MARK: - Верхняя панель
struct TopBar: View {
    @Binding var showTelegramAlert: Bool

    var body: some View {
        HStack {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.accentGreen.opacity(0.18))
                        .frame(width: 42, height: 42)
                    Image(systemName: "signature")
                        .foregroundColor(.accentGreen)
                        .font(.system(size: 20, weight: .semibold))
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("MYSIGNER")
                            .font(.system(size: 18, weight: .heavy))
                            .foregroundColor(.white)
                        Text("iOS")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.accentGreen)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accentGreen.opacity(0.15))
                            .clipShape(Capsule())
                    }
                    Text("IPA Signer • Rust Core")
                        .font(.system(size: 11))
                        .foregroundColor(.textGray)
                }
            }

            Spacer()

            Button {
                showTelegramAlert = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 13))
                    Text("TG")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundColor(.accentGreen)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.cardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.accentGreen.opacity(0.4), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Вкладка Главная
struct HomeTab: View {
    let status: String
    let ipaPath: String
    let isChecking: Bool
    let onPick: () -> Void
    let onCheck: () -> Void
    let onVersion: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Статус-карточка
                HStack {
                    Circle()
                        .fill(Color.accentGreen)
                        .frame(width: 10, height: 10)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Готово к запуску")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        Text(status)
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                    }
                    Spacer()
                    Text("ARM64")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.accentGreen)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.accentGreen.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .padding()
                .background(Color.cardDark)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.accentGreen.opacity(0.3), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Главная кнопка
                Button(action: onPick) {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ВЫБРАТЬ IPA")
                                .font(.system(size: 18, weight: .heavy))
                            Text("Подписать приложение")
                                .font(.system(size: 12, weight: .medium))
                                .opacity(0.8)
                        }
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)
                    .frame(maxWidth: .infinity)
                    .background(Color.accentGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: Color.accentGreen.opacity(0.4), radius: 12, x: 0, y: 4)
                }

                // Блок релиза
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("> ТЕКУЩИЙ РЕЛИЗ: v0.1.0-b1")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(.yellow)
                        Spacer()
                        Text("ALPHA")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.yellow.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    Text("• Rust-ядро для проверки IPA\n• Быстрый разбор ZIP/plist\n• Готово к интеграции подписи")
                        .font(.system(size: 12))
                        .foregroundColor(.textGray)
                }
                .padding()
                .background(Color.cardDark)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.yellow.opacity(0.3), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Кнопки действий
                HStack(spacing: 10) {
                    Button(action: onCheck) {
                        Label("Проверить", systemImage: "checkmark.shield")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.cardDark)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(ipaPath.isEmpty || isChecking)

                    Button(action: onVersion) {
                        Label("Ядро", systemImage: "cpu")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.cardDark)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                // Блок профиля
                VStack(alignment: .leading, spacing: 12) {
                    Text("АККАУНТ И ПОДПИСЬ")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(.textGray)

                    HStack {
                        Image(systemName: "person.2.fill")
                            .foregroundColor(.accentGreen)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Аккаунт не подключён")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                            Text("Выбери сертификат и профиль для подписи в «Профиль».")
                                .font(.system(size: 12))
                                .foregroundColor(.textGray)
                        }
                    }

                    Button {
                        // переход на профиль
                    } label: {
                        HStack {
                            Image(systemName: "person.badge.key")
                            Text("Открыть Профиль")
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.accentGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.accentGreen.opacity(0.12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accentGreen.opacity(0.4), lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
                .background(Color.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Вкладка Управление
struct ControlTab: View {
    let ipaPath: String
    let status: String
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(title: "УПРАВЛЕНИЕ") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("IPA:")
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                        Text(ipaPath.isEmpty ? "не выбран" : ipaPath)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                            .lineLimit(2)
                        Text(status)
                            .font(.system(size: 12))
                            .foregroundColor(.accentGreen)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

// MARK: - Вкладка Дополнения
struct AddonsTab: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(title: "ДОПОЛНЕНИЯ") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Интеграция zsign")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text("Модуль подписи на Rust будет добавлен в следующем обновлении.")
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

// MARK: - Вкладка Профиль
struct ProfileTab: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(title: "ПРОФИЛЬ") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сертификат (.p12)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text("Добавь сертификат и профиль, чтобы подписывать IPA.")
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

// MARK: - Вкладка Настройки
struct SettingsTab: View {
    @Binding var useCertificate: Bool
    @Binding var winterEvent: Bool
    @Binding var proMotion: Bool
    @Binding var renderScale: String
    @Binding var ramMode: String
    @Binding var selectedLang: String

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Microsoft (заглушка)
                Card(title: "APPLE АККАУНТ") {
                    ToggleRow(
                        icon: "key.fill",
                        title: "Вход через Apple (лицензия)",
                        subtitle: "По стоку выключено: приложение работает офлайн, как обычно.",
                        isOn: $useCertificate
                    )
                }

                // Интерфейс
                Card(title: "ИНТЕРФЕЙС И СОБЫТИЯ") {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Язык интерфейса:")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $selectedLang) {
                                Text("Русский").tag("Русский")
                                Text("English").tag("English")
                            }
                            .pickerStyle(.menu)
                            .tint(.accentGreen)
                        }

                        Divider().background(Color.white.opacity(0.1))

                        ToggleRow(
                            icon: "snowflake",
                            title: "Зимний ивент",
                            subtitle: "Плавный снегопад и зимние акценты в шапке.",
                            isOn: $winterEvent
                        )
                    }
                }

                // Производительность
                Card(title: "ПРОИЗВОДИТЕЛЬНОСТЬ") {
                    VStack(spacing: 12) {
                        ToggleRow(
                            icon: "gauge.with.dots.needle.67percent",
                            title: "ProMotion 120Hz",
                            subtitle: "Частота кадров разблокирована до 120 FPS.",
                            isOn: $proMotion
                        )

                        Divider().background(Color.white.opacity(0.1))

                        HStack {
                            Text("Масштаб рендера:")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $renderScale) {
                                Text("100% (Нативное)").tag("100% (Нативное)")
                                Text("75%").tag("75%")
                                Text("50%").tag("50%")
                            }
                            .pickerStyle(.menu)
                            .tint(.accentGreen)
                        }

                        HStack {
                            Text("Выделение памяти RAM:")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $ramMode) {
                                Text("Авто (Реком.)").tag("Авто (Реком.)")
                                Text("2 ГБ").tag("2 ГБ")
                                Text("4 ГБ").tag("4 ГБ")
                                Text("6 ГБ").tag("6 ГБ")
                            }
                            .pickerStyle(.menu)
                            .tint(.accentGreen)
                        }

                        Text("Автоматический лимит под ваш iPhone: ~5.0 ГБ (максимум без вылетов)")
                            .font(.system(size: 11))
                            .foregroundColor(.textGray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Общие компоненты
struct Card<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(.textGray)
                .tracking(1.2)
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct ToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accentGreen)
                .font(.system(size: 18))
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.textGray)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(.accentGreen)
        }
    }
}

// MARK: - Нижняя таб-панель
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let items: [(icon: String, title: String)] = [
        ("play.circle.fill", "Главная"),
        ("gamecontroller.fill", "Управление"),
        ("puzzlepiece.fill", "Дополнения"),
        ("person.circle.fill", "Профиль"),
        ("gearshape.fill", "Настройки")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { index in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: items[index].icon)
                            .font(.system(size: 18))
                        Text(items[index].title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(selectedTab == index ? .accentGreen : .textGray)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(selectedTab == index ? Color.accentGreen.opacity(0.15) : Color.clear)
                    )
                }
            }
        }
        .padding(6)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }
}

// MARK: - Снегопад
struct SnowfallView: View {
    var body: some View {
        GeometryReader { geo in
            ForEach(0..<40, id: \.self) { i in
                Circle()
                    .fill(Color.white.opacity(Double.random(in: 0.1...0.4)))
                    .frame(width: CGFloat.random(in: 2...5), height: CGFloat.random(in: 2...5))
                    .position(
                        x: CGFloat.random(in: 0...geo.size.width),
                        y: CGFloat.random(in: 0...geo.size.height)
                    )
            }
        }
    }
}

// MARK: - DocumentPicker
struct DocumentPicker: UIViewControllerRepresentable {
    var onPick: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let ipaType = UTType(filenameExtension: "ipa") ?? .data
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [ipaType], asCopy: true)
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onPick(url)
        }
    }
}
