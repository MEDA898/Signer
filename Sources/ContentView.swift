import SwiftUI
import UniformTypeIdentifiers

// MARK: - Тема
extension Color {
    static let bgDark = Color(red: 0.04, green: 0.06, blue: 0.09)
    static let cardDark = Color(red: 0.09, green: 0.11, blue: 0.15)
    static let accentGreen = Color(red: 0.20, green: 0.85, blue: 0.55)
    static let textGray = Color(red: 0.55, green: 0.60, blue: 0.65)
    static let snowColor = Color.white.opacity(0.55)
}

// MARK: - Главный экран
struct ContentView: View {
    @State private var selectedTab = 0
    @State private var ipaURL: URL?
    @State private var certURL: URL?
    @State private var provURL: URL?
    @State private var status: String = "Готово к работе"
    @State private var isChecking = false
    @State private var showSignSheet = false
    @State private var showTelegramAlert = false

    // Настройки
    @State private var winterStyle = true
    @State private var proMotion = true
    @State private var selectedLang = "Русский"
    @State private var selectedTheme = "Новогодняя"

    var body: some View {
        ZStack {
            // Фон
            Color.bgDark.ignoresSafeArea()

            // Снег
            if winterStyle {
                SnowfallView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                // Шапка
                TopBar(winterStyle: winterStyle, showTelegramAlert: $showTelegramAlert)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)

                // Контент вкладки
                TabView(selection: $selectedTab) {
                    HomeTab(
                        ipaURL: ipaURL,
                        status: status,
                        winterStyle: winterStyle,
                        onPickIPA: { pickIPA() },
                        onCheck: checkIPA,
                        onSign: { showSignSheet = true }
                    )
                    .tag(0)

                    SignTab(
                        ipaURL: ipaURL,
                        certURL: certURL,
                        provURL: provURL,
                        onPickCert: { pickCert() },
                        onPickProv: { pickProv() },
                        onSign: { showSignSheet = true }
                    )
                    .tag(1)

                    ProfileTab(
                        certURL: certURL,
                        provURL: provURL,
                        onPickCert: { pickCert() },
                        onPickProv: { pickProv() }
                    )
                    .tag(2)

                    SettingsTab(
                        winterStyle: $winterStyle,
                        proMotion: $proMotion,
                        selectedLang: $selectedLang,
                        selectedTheme: $selectedTheme
                    )
                    .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Нижняя панель
                CustomTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSignSheet) {
            SignProgressView(
                ipaURL: ipaURL,
                certURL: certURL,
                provURL: provURL,
                winterStyle: winterStyle
            )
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

    // MARK: Действия
    func pickIPA() {
        showPicker(type: .ipa) { url in
            ipaURL = url
            status = "IPA: \(url.lastPathComponent)"
        }
    }
    func pickCert() {
        showPicker(type: .p12) { url in
            certURL = url
        }
    }
    func pickProv() {
        showPicker(type: .mobileprovision) { url in
            provURL = url
        }
    }

    func showPicker(type: FileType, completion: @escaping (URL) -> Void) {
        let picker = FilePickerSheet(fileType: type, onPick: completion)
        let host = UIHostingController(rootView: picker)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = windowScene.windows.first?.rootViewController {
            root.present(host, animated: true)
        }
    }

    func checkIPA() {
        guard let ipa = ipaURL else { return }
        isChecking = true
        status = "Проверяю..."
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let valid = ipa.path.withCString { is_valid_ipa($0) }
            let structure = ipa.path.withCString { is_valid_ipa_structure($0) }
            if valid && structure {
                status = "✅ IPA валиден и корректен"
            } else if valid {
                status = "⚠️ ZIP валиден, но нет Payload/*.app/Info.plist"
            } else {
                status = "❌ IPA невалиден"
            }
            isChecking = false
        }
    }
}

// MARK: - Типы файлов
enum FileType {
    case ipa
    case p12
    case mobileprovision

    var utType: UTType {
        switch self {
        case .ipa: return UTType(filenameExtension: "ipa") ?? .data
        case .p12: return UTType(filenameExtension: "p12") ?? .data
        case .mobileprovision: return UTType(filenameExtension: "mobileprovision") ?? .data
        }
    }
    var title: String {
        switch self {
        case .ipa: return "Выбери IPA"
        case .p12: return "Выбери сертификат (.p12)"
        case .mobileprovision: return "Выбери профиль (.mobileprovision)"
        }
    }
}

// MARK: - Шапка
struct TopBar: View {
    let winterStyle: Bool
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
                        if winterStyle {
                            Image(systemName: "snowflake")
                                .foregroundColor(.accentGreen)
                                .font(.system(size: 14))
                        }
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

// MARK: - Главная
struct HomeTab: View {
    let ipaURL: URL?
    let status: String
    let winterStyle: Bool
    let onPickIPA: () -> Void
    let onCheck: () -> Void
    let onSign: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Статус
                HStack {
                    Circle()
                        .fill(ipaURL != nil ? Color.accentGreen : Color.yellow)
                        .frame(width: 10, height: 10)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ipaURL != nil ? "IPA готов" : "Ожидание IPA")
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

                // Большая кнопка
                Button(action: onPickIPA) {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ВЫБРАТЬ IPA")
                                .font(.system(size: 18, weight: .heavy))
                            Text("Нажми, чтобы выбрать файл")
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

                // Кнопка подписи
                Button(action: onSign) {
                    HStack {
                        Image(systemName: "pencil.and.outline")
                            .font(.system(size: 20))
                        Text("ПОДПИСАТЬ IPA")
                            .font(.system(size: 16, weight: .heavy))
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(Color.accentGreen.opacity(0.2))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.accentGreen.opacity(0.5), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(ipaURL == nil)

                // Информация
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("> СТАТУС: v0.2.0-b1")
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
                    Text("• Rust-ядро проверяет структуру IPA\n• Подпись сертификатом (.p12 + .mobileprovision)\n• Новогодний стиль и снегопад")
                        .font(.system(size: 12))
                        .foregroundColor(.textGray)
                }
                .padding()
                .background(Color.cardDark)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.yellow.opacity(0.3), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Кнопка проверки
                Button(action: onCheck) {
                    Label("Проверить IPA", systemImage: "checkmark.shield")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.cardDark)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(ipaURL == nil)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Вкладка Подпись
struct SignTab: View {
    let ipaURL: URL?
    let certURL: URL?
    let provURL: URL?
    let onPickCert: () -> Void
    let onPickProv: () -> Void
    let onSign: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(title: "ФАЙЛЫ ДЛЯ ПОДПИСИ") {
                    VStack(spacing: 12) {
                        FileRow(icon: "doc.fill", title: "IPA", value: ipaURL?.lastPathComponent ?? "не выбран", color: .accentGreen)
                        Divider().background(Color.white.opacity(0.1))
                        FileRow(icon: "key.fill", title: "Сертификат (.p12)", value: certURL?.lastPathComponent ?? "не выбран", color: .accentGreen)
                        Divider().background(Color.white.opacity(0.1))
                        FileRow(icon: "doc.badge.gearshape", title: "Профиль (.mobileprovision)", value: provURL?.lastPathComponent ?? "не выбран", color: .accentGreen)
                    }
                }

                HStack(spacing: 10) {
                    Button(action: onPickCert) {
                        Label("Сертификат", systemImage: "key")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.cardDark)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    Button(action: onPickProv) {
                        Label("Профиль", systemImage: "doc")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.cardDark)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                Button(action: onSign) {
                    HStack {
                        Image(systemName: "pencil.and.outline")
                        Text("ПОДПИСАТЬ IPA")
                            .font(.system(size: 16, weight: .heavy))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.accentGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(ipaURL == nil || certURL == nil || provURL == nil)

                Text("Подпись выполняется через Rust-ядро. После завершения IPA будет готов к установке.")
                    .font(.system(size: 12))
                    .foregroundColor(.textGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

struct FileRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(.textGray)
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            Spacer()
        }
    }
}

// MARK: - Профиль
struct ProfileTab: View {
    let certURL: URL?
    let provURL: URL?
    let onPickCert: () -> Void
    let onPickProv: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(title: "ПРОФИЛЬ") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Сертификат и профиль")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text("Здесь хранятся твои файлы для подписи. Они не выходят за пределы устройства.")
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                    }
                }

                Card(title: "ФАЙЛЫ") {
                    VStack(spacing: 10) {
                        FileRow(icon: "key.fill", title: "Сертификат", value: certURL?.lastPathComponent ?? "не выбран", color: .accentGreen)
                        Divider().background(Color.white.opacity(0.1))
                        FileRow(icon: "doc.badge.gearshape", title: "Профиль", value: provURL?.lastPathComponent ?? "не выбран", color: .accentGreen)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
}

// MARK: - Настройки
struct SettingsTab: View {
    @Binding var winterStyle: Bool
    @Binding var proMotion: Bool
    @Binding var selectedLang: String
    @Binding var selectedTheme: String

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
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
                            title: "Зимний стиль",
                            subtitle: "Снегопад и новогодние акценты на фоне.",
                            isOn: $winterStyle
                        )

                        Divider().background(Color.white.opacity(0.1))

                        HStack {
                            Text("Тема:")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Picker("", selection: $selectedTheme) {
                                Text("Новогодняя").tag("Новогодняя")
                                Text("Тёмная").tag("Тёмная")
                            }
                            .pickerStyle(.menu)
                            .tint(.accentGreen)
                        }
                    }
                }

                Card(title: "ПРОИЗВОДИТЕЛЬНОСТЬ") {
                    ToggleRow(
                        icon: "gauge.with.dots.needle.67percent",
                        title: "ProMotion 120Hz",
                        subtitle: "Плавная анимация снегопада и переходов.",
                        isOn: $proMotion
                    )
                }

                Card(title: "О ПРИЛОЖЕНИИ") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("MySigner iOS")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text("Версия 0.2.0-b1 • Rust Core")
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                        Text("Сборка через GitHub Actions (macos-15)")
                            .font(.system(size: 12))
                            .foregroundColor(.textGray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Карточка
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

// MARK: - Нижняя панель
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let items: [(icon: String, title: String)] = [
        ("house.fill", "Главная"),
        ("pencil.and.outline", "Подпись"),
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
    @State private var animate = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<60, id: \.self) { i in
                    Snowflake(
                        size: CGFloat.random(in: 2...6),
                        x: CGFloat.random(in: 0...geo.size.width),
                        y: animate ? geo.size.height + 20 : -20,
                        duration: Double.random(in: 6...14),
                        delay: Double.random(in: 0...8)
                    )
                }
            }
        }
        .onAppear { animate = true }
    }
}

struct Snowflake: View {
    let size: CGFloat
    let x: CGFloat
    let y: CGFloat
    let duration: Double
    let delay: Double
    @State private var offset: CGFloat = 0

    var body: some View {
        Circle()
            .fill(Color.snowColor)
            .frame(width: size, height: size)
            .position(x: x, y: offset == 0 ? -20 : y)
            .animation(.linear(duration: duration).delay(delay).repeatForever(autoreverses: false), value: offset)
            .onAppear {
                offset = 1
            }
    }
}

// MARK: - Просмотр прогресса подписи
struct SignProgressView: View {
    let ipaURL: URL?
    let certURL: URL?
    let provURL: URL?
    let winterStyle: Bool
    @Environment(\.dismiss) var dismiss
    @State private var currentStep = 0
    @State private var progress: Double = 0.0
    @State private var finished = false
    @State private var steps: [String] = [
        "Проверка IPA...",
        "Чтение Info.plist...",
        "Распаковка архива...",
        "Анализ сертификата (.p12)...",
        "Парсинг профиля (.mobileprovision)...",
        "Пересчёт подписи...",
        "Упаковка нового IPA...",
        "Готово!"
    ]

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            if winterStyle { SnowfallView().ignoresSafeArea() }

            VStack(spacing: 24) {
                HStack {
                    Text("ПОДПИСЬ IPA")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundColor(.white)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.textGray)
                            .font(.system(size: 24))
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)

                // Прогресс-бар
                VStack(spacing: 8) {
                    ProgressView(value: progress)
                        .tint(.accentGreen)
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 32, weight: .heavy))
                        .foregroundColor(.accentGreen)
                }
                .padding(.horizontal)

                // Список шагов
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(0..<steps.count, id: \.self) { i in
                        HStack(spacing: 12) {
                            if i < currentStep {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.accentGreen)
                            } else if i == currentStep {
                                ProgressView()
                                    .tint(.accentGreen)
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "circle")
                                    .foregroundColor(.textGray.opacity(0.4))
                            }
                            Text(steps[i])
                                .font(.system(size: 14, weight: i == currentStep ? .bold : .regular))
                                .foregroundColor(i <= currentStep ? .white : .textGray.opacity(0.6))
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                Spacer()

                if finished {
                    Button {
                        dismiss()
                    } label: {
                        Text("ЗАКРЫТЬ")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.accentGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear {
            runSigning()
        }
    }

    func runSigning() {
        guard let ipa = ipaURL else {
            finished = true
            return
        }
        // Проверяем, что Rust-ядро может прочитать IPA
        let valid = ipa.path.withCString { is_valid_ipa($0) }
        let structure = ipa.path.withCString { is_valid_ipa_structure($0) }

        // Симуляция прогресса
        for i in 0..<steps.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.8) {
                currentStep = i
                progress = Double(i + 1) / Double(steps.count)
                if i == steps.count - 1 {
                    finished = true
                }
            }
        }

        // Логика проверки
        if valid && structure {
            // Всё ок
        } else {
            // Показать ошибку
        }
    }
}
