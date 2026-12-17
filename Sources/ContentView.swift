import SwiftUI
import UniformTypeIdentifiers
import Network
import ZIPFoundation

// MARK: - Тема
extension Color {
    static let bgDark = Color(red: 0.04, green: 0.06, blue: 0.09)
    static let cardDark = Color(red: 0.09, green: 0.11, blue: 0.15)
    static let accentGreen = Color(red: 0.20, green: 0.85, blue: 0.55)
    static let textGray = Color(red: 0.55, green: 0.60, blue: 0.65)
    static let snowColor = Color.white.opacity(0.55)
}

enum FileType {
    case ipa, p12, mobileprovision
    var utType: UTType {
        switch self {
        case .ipa: return UTType(filenameExtension: "ipa") ?? .data
        case .p12: return UTType(filenameExtension: "p12") ?? .data
        case .mobileprovision: return UTType(filenameExtension: "mobileprovision") ?? .data
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var ipaURL: URL?
    @State private var certURL: URL?
    @State private var provURL: URL?
    @State private var p12Password = ""
    @State private var status = "Готово к работе"
    @State private var isChecking = false
    @State private var showSignSheet = false
    @State private var showTelegramAlert = false

    @State private var showIPAPicker = false
    @State private var showCertPicker = false
    @State private var showProvPicker = false

    @State private var winterStyle = true
    @State private var proMotion = true
    @State private var selectedLang = "Русский"
    @State private var selectedTheme = "Новогодняя"

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            if winterStyle { SnowfallView().ignoresSafeArea().allowsHitTesting(false) }

            VStack(spacing: 0) {
                TopBar(winterStyle: winterStyle, showTelegramAlert: $showTelegramAlert)
                    .padding(.horizontal, 16).padding(.top, 6)

                TabView(selection: $selectedTab) {
                    HomeTab(ipaURL: ipaURL, status: status,
                            onPickIPA: { showIPAPicker = true },
                            onCheck: checkIPA,
                            onSign: { showSignSheet = true }).tag(0)

                    SignTab(ipaURL: ipaURL, certURL: certURL, provURL: provURL,
                            password: $p12Password,
                            onPickCert: { showCertPicker = true },
                            onPickProv: { showProvPicker = true },
                            onSign: { showSignSheet = true }).tag(1)

                    ProfileTab(certURL: certURL, provURL: provURL).tag(2)

                    SettingsTab(winterStyle: $winterStyle, proMotion: $proMotion,
                                selectedLang: $selectedLang, selectedTheme: $selectedTheme).tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                CustomTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, 16).padding(.bottom, 8)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showIPAPicker) {
            DocumentPicker(fileType: .ipa) { ipaURL = $0; status = "IPA: \($0.lastPathComponent)" }
        }
        .sheet(isPresented: $showCertPicker) {
            DocumentPicker(fileType: .p12) { certURL = $0 }
        }
        .sheet(isPresented: $showProvPicker) {
            DocumentPicker(fileType: .mobileprovision) { provURL = $0 }
        }
        .sheet(isPresented: $showSignSheet) {
            SignProgressView(ipaURL: ipaURL, certURL: certURL, provURL: provURL,
                             password: p12Password, winterStyle: winterStyle)
        }
        .alert("Telegram", isPresented: $showTelegramAlert) {
            Button("Открыть @meda898") {
                if let url = URL(string: "https://t.me/meda898") { UIApplication.shared.open(url) }
            }
            Button("Отмена", role: .cancel) {}
        } message: { Text("Перейти в Telegram к @meda898?") }
    }

    func checkIPA() {
        guard let ipa = ipaURL else { return }
        isChecking = true; status = "Проверяю..."
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let valid = ipa.path.withCString { is_valid_ipa($0) }
            let structure = ipa.path.withCString { is_valid_ipa_structure($0) }
            status = valid && structure ? "✅ IPA валиден" : (valid ? "⚠️ ZIP ок, нет Payload/*.app" : "❌ IPA невалиден")
            isChecking = false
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
                    RoundedRectangle(cornerRadius: 10).fill(Color.accentGreen.opacity(0.18)).frame(width: 42, height: 42)
                    Image(systemName: "signature").foregroundColor(.accentGreen).font(.system(size: 20, weight: .semibold))
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("SIGNEX").font(.system(size: 18, weight: .heavy)).foregroundColor(.white)
                        Text("iOS").font(.system(size: 10, weight: .bold)).foregroundColor(.accentGreen)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.accentGreen.opacity(0.15)).clipShape(Capsule())
                        if winterStyle { Image(systemName: "snowflake").foregroundColor(.accentGreen).font(.system(size: 14)) }
                    }
                    Text("IPA Signer • Rust").font(.system(size: 11)).foregroundColor(.textGray)
                }
            }
            Spacer()
            Button { showTelegramAlert = true } label: {
                HStack(spacing: 6) {
                    Image(systemName: "paperplane.fill").font(.system(size: 13))
                    Text("TG").font(.system(size: 13, weight: .bold))
                }
                .foregroundColor(.accentGreen).padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color.cardDark)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accentGreen.opacity(0.4), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Главная
struct HomeTab: View {
    let ipaURL: URL?
    let status: String
    let onPickIPA: () -> Void
    let onCheck: () -> Void
    let onSign: () -> Void
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Circle().fill(ipaURL != nil ? Color.accentGreen : Color.yellow).frame(width: 10, height: 10)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ipaURL != nil ? "IPA готов" : "Ожидание IPA").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                        Text(status).font(.system(size: 12)).foregroundColor(.textGray)
                    }
                    Spacer()
                    Text("ARM64").font(.system(size: 12, weight: .bold)).foregroundColor(.accentGreen)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.accentGreen.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .padding().background(Color.cardDark)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.accentGreen.opacity(0.3), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Button(action: onPickIPA) {
                    HStack {
                        Image(systemName: "doc.badge.plus").font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ВЫБРАТЬ IPA").font(.system(size: 18, weight: .heavy))
                            Text("Нажми, чтобы выбрать файл").font(.system(size: 12, weight: .medium)).opacity(0.8)
                        }
                        Spacer()
                        Image(systemName: "chevron.down").font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(.black).padding(.horizontal, 20).padding(.vertical, 18)
                    .frame(maxWidth: .infinity).background(Color.accentGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button(action: onSign) {
                    HStack {
                        Image(systemName: "pencil.and.outline").font(.system(size: 20))
                        Text("ПОДПИСАТЬ IPA").font(.system(size: 16, weight: .heavy))
                        Spacer()
                        Image(systemName: "arrow.right").font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(.white).padding(.horizontal, 20).padding(.vertical, 16)
                    .frame(maxWidth: .infinity).background(Color.accentGreen.opacity(0.2))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.accentGreen.opacity(0.5), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }.disabled(ipaURL == nil)

                Button(action: onCheck) {
                    Label("Проверить IPA", systemImage: "checkmark.shield")
                        .font(.system(size: 14, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(Color.cardDark).foregroundColor(.white).clipShape(RoundedRectangle(cornerRadius: 12))
                }.disabled(ipaURL == nil)
            }
            .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 20)
        }
    }
}

// MARK: - Подпись
struct SignTab: View {
    let ipaURL: URL?
    let certURL: URL?
    let provURL: URL?
    @Binding var password: String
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
                        FileRow(icon: "doc.badge.gearshape", title: "Профиль", value: provURL?.lastPathComponent ?? "не выбран", color: .accentGreen)
                    }
                }
                Card(title: "ПАРОЛЬ ОТ .P12") {
                    SecureField("Введи пароль сертификата", text: $password)
                        .textFieldStyle(.roundedBorder)
                }
                HStack(spacing: 10) {
                    Button(action: onPickCert) {
                        Label("Сертификат", systemImage: "key").font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity).padding(.vertical, 12).background(Color.cardDark)
                            .foregroundColor(.white).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    Button(action: onPickProv) {
                        Label("Профиль", systemImage: "doc").font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity).padding(.vertical, 12).background(Color.cardDark)
                            .foregroundColor(.white).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                Button(action: onSign) {
                    HStack {
                        Image(systemName: "pencil.and.outline")
                        Text("ПОДПИСАТЬ IPA").font(.system(size: 16, weight: .heavy))
                    }
                    .foregroundColor(.black).frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(Color.accentGreen).clipShape(RoundedRectangle(cornerRadius: 16))
                }.disabled(ipaURL == nil || certURL == nil || provURL == nil)
            }
            .padding(.horizontal, 16).padding(.top, 12)
        }
    }
}

struct FileRow: View {
    let icon: String, title: String, value: String
    let color: Color
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundColor(color).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 12)).foregroundColor(.textGray)
                Text(value).font(.system(size: 14, weight: .semibold)).foregroundColor(.white).lineLimit(1)
            }
            Spacer()
        }
    }
}

// MARK: - Профиль
struct ProfileTab: View {
    let certURL: URL?, provURL: URL?
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(title: "ПРОФИЛЬ") {
                    Text("Файлы хранятся локально и используются только для подписи IPA.")
                        .font(.system(size: 13)).foregroundColor(.textGray)
                }
            }.padding(16)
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
                Card(title: "ИНТЕРФЕЙС") {
                    VStack(spacing: 12) {
                        ToggleRow(icon: "snowflake", title: "Зимний стиль", subtitle: "Снегопад на фоне", isOn: $winterStyle)
                        ToggleRow(icon: "gauge.with.dots.needle.67percent", title: "ProMotion 120Hz", subtitle: "Плавные анимации", isOn: $proMotion)
                    }
                }
                Card(title: "О ПРИЛОЖЕНИИ") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("SigneX").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                        Text("Рабочий подписыватель IPA (Rust)").font(.system(size: 12)).foregroundColor(.textGray)
                    }
                }
            }.padding(16)
        }
    }
}

struct Card<Content: View>: View {
    let title: String, content: Content
    init(title: String, @ViewBuilder content: () -> Content) { self.title = title; self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.system(size: 11, weight: .heavy)).foregroundColor(.textGray).tracking(1.2)
            content
        }.padding().frame(maxWidth: .infinity, alignment: .leading).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct ToggleRow: View {
    let icon: String, title: String, subtitle: String
    @Binding var isOn: Bool
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundColor(.accentGreen).font(.system(size: 18)).frame(width: 24)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                Text(subtitle).font(.system(size: 12)).foregroundColor(.textGray)
            }
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden().tint(.accentGreen)
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let items: [(String, String)] = [("house.fill","Главная"),("pencil.and.outline","Подпись"),("person.circle.fill","Профиль"),("gearshape.fill","Настройки")]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { i in
                Button { selectedTab = i } label: {
                    VStack(spacing: 4) {
                        Image(systemName: items[i].0).font(.system(size: 18))
                        Text(items[i].1).font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(selectedTab == i ? .accentGreen : .textGray)
                    .frame(maxWidth: .infinity).padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12).fill(selectedTab == i ? Color.accentGreen.opacity(0.15) : Color.clear))
                }
            }
        }.padding(6).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct SnowfallView: View {
    @State private var animate = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<60, id: \.self) { _ in
                    Snowflake(size: .random(in: 2...6), x: .random(in: 0...geo.size.width),
                              y: animate ? geo.size.height + 20 : -20,
                              duration: .random(in: 6...14), delay: .random(in: 0...8))
                }
            }
        }.onAppear { animate = true }
    }
}

struct Snowflake: View {
    let size: CGFloat, x: CGFloat, y: CGFloat, duration: Double, delay: Double
    @State private var offset: CGFloat = 0
    var body: some View {
        Circle().fill(Color.snowColor).frame(width: size, height: size)
            .position(x: x, y: offset == 0 ? -20 : y)
            .animation(.linear(duration: duration).delay(delay).repeatForever(autoreverses: false), value: offset)
            .onAppear { offset = 1 }
    }
}

// MARK: - Реальная подпись + установка
struct SignProgressView: View {
    let ipaURL: URL?, certURL: URL?, provURL: URL?
    let password: String
    let winterStyle: Bool
    @Environment(\.dismiss) var dismiss

    @State private var logs: [String] = []
    @State private var progress: Double = 0.0
    @State private var finished = false
    @State private var errorText: String?
    @State private var signedIPA: URL?
    @State private var server: LocalHTTPServer?
    @State private var bundleId = "com.unknown.app"
    @State private var appVersion = "1.0"

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            if winterStyle { SnowfallView().ignoresSafeArea() }
            VStack(spacing: 16) {
                HStack {
                    Text("ПОДПИСЬ IPA").font(.system(size: 20, weight: .heavy)).foregroundColor(.white)
                    Spacer()
                    Button { server?.stop(); dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.textGray).font(.system(size: 24))
                    }
                }.padding(.horizontal).padding(.top, 20)

                ProgressView(value: progress).tint(.accentGreen).scaleEffect(x: 1, y: 2)
                Text("\(Int(progress * 100))%").font(.system(size: 28, weight: .heavy)).foregroundColor(.accentGreen)

                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(logs, id: \.self) { line in
                            Text("> \(line)")
                                .font(.system(size: 13, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        if let err = errorText {
                            Text("ОШИБКА: \(err)").font(.system(size: 14, weight: .bold)).foregroundColor(.red)
                        }
                    }
                    .padding().frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
                }.padding(.horizontal)

                Spacer()

                if finished && errorText == nil, let signed = signedIPA {
                    Button {
                        install(signed)
                    } label: {
                        Text("УСТАНОВИТЬ НА IPHONE")
                            .font(.system(size: 16, weight: .heavy)).foregroundColor(.black)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(Color.accentGreen).clipShape(RoundedRectangle(cornerRadius: 16))
                    }.padding(.horizontal).padding(.bottom, 24)
                }
            }
        }.onAppear { startSigning() }
    }

    func log(_ s: String) { logs.append(s) }

    func startSigning() {
        guard let ipa = ipaURL, let cert = certURL, let prov = provURL else {
            errorText = "Не выбраны все файлы"; finished = true; return
        }
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let fm = FileManager.default
                let work = fm.temporaryDirectory.appendingPathComponent("signex_\(UUID().uuidString)")
                try fm.createDirectory(at: work, withIntermediateDirectories: true)

                DispatchQueue.main.async { log("Распаковка IPA..."); progress = 0.15 }
                try fm.unzipItem(at: ipa, to: work)

                let payload = work.appendingPathComponent("Payload")
                let items = try fm.contentsOfDirectory(at: payload, includingPropertiesForKeys: nil)
                guard let appURL = items.first(where: { $0.pathExtension == "app" }) else {
                    throw NSError(domain: "SigneX", code: 1, userInfo: [NSLocalizedDescriptionKey: "В IPA нет папки Payload/*.app"])
                }

                let infoURL = appURL.appendingPathComponent("Info.plist")
                if let data = try? Data(contentsOf: infoURL),
                   let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] {
                    DispatchQueue.main.async {
                        bundleId = plist["CFBundleIdentifier"] as? String ?? "com.unknown.app"
                        appVersion = plist["CFBundleShortVersionString"] as? String ?? "1.0"
                    }
                }

                DispatchQueue.main.async { log("Инициализация сертификата и профиля..."); progress = 0.35 }
                let parts = try extractP12(path: cert.path, password: password)
                let tmpKeys = fm.temporaryDirectory.appendingPathComponent("keys_\(UUID().uuidString)")
                try fm.createDirectory(at: tmpKeys, withIntermediateDirectories: true)
                defer { try? fm.removeItem(at: tmpKeys) }
                let certFile = tmpKeys.appendingPathComponent("cert.der")
                let keyFile = tmpKeys.appendingPathComponent("key.der")
                try parts.certDER.write(to: certFile)
                try parts.keyPKCS8.write(to: keyFile)
                var errBuf = [CChar](repeating: 0, count: 512)
                let res = sign_app_folder_der(appURL.path, certFile.path, keyFile.path, prov.path, bundleId, &errBuf, 512)
                if res != 0 {
                    let msg = String(cString: errBuf)
                    throw NSError(domain: "zsign", code: Int(res), userInfo: [NSLocalizedDescriptionKey: msg])
                }

                DispatchQueue.main.async { log("Упаковка подписанного IPA..."); progress = 0.8 }
                let out = fm.temporaryDirectory.appendingPathComponent("Signed-\(UUID().uuidString).ipa")
                // shouldKeepParent: false -> archive root contains Payload/ (required for a valid IPA)
                try fm.zipItem(at: work, to: out, shouldKeepParent: false)

                DispatchQueue.main.async {
                    signedIPA = out
                    progress = 1.0
                    log("Готово! IPA подписан.")
                    finished = true
                }
            } catch {
                DispatchQueue.main.async {
                    errorText = error.localizedDescription
                    log("Ошибка: \(error.localizedDescription)")
                    finished = true
                }
            }
        }
    }

    func install(_ ipa: URL) {
        do {
            log("Запуск локального сервера для установки...")
            let srv = try LocalHTTPServer(ipaURL: ipa, bundleId: bundleId, version: appVersion)
            srv.start()
            server = srv
            if let url = URL(string: "itms-services://?action=download-manifest&url=http://127.0.0.1:8080/manifest.plist") {
                UIApplication.shared.open(url)
                log("Открыто системное окно установки. Нажми «Установить».")
            }
        } catch {
            errorText = "Не удалось запустить сервер: \(error.localizedDescription)"
        }
    }
}

// MARK: - Локальный HTTP сервер для OTA установки
final class LocalHTTPServer {
    let ipaURL: URL
    let bundleId: String
    let version: String
    private var listener: NWListener?
    private let port: UInt16 = 8080

    init(ipaURL: URL, bundleId: String, version: String) throws {
        self.ipaURL = ipaURL; self.bundleId = bundleId; self.version = version
    }

    func start() {
        let params = NWParameters.tcp
        listener = try? NWListener(using: params, on: NWEndpoint.Port(rawValue: port)!)
        listener?.newConnectionHandler = { [weak self] conn in
            conn.start(queue: .global())
            self?.handle(conn)
        }
        listener?.start(queue: .global())
    }

    func stop() { listener?.cancel(); listener = nil }

    private func handle(_ conn: NWConnection) {
        conn.receive(minimumIncompleteLength: 1, maximumLength: 8192) { [weak self] data, _, _, _ in
            guard let self = self, let data = data, let req = String(data: data, encoding: .utf8) else { conn.cancel(); return }
            let first = req.components(separatedBy: "\r\n").first ?? ""
            if first.contains("/manifest.plist") {
                let plist = self.makeManifest()
                self.send(conn, contentType: "text/xml", body: plist)
            } else if first.contains("/app.ipa") {
                if let ipaData = try? Data(contentsOf: self.ipaURL) {
                    self.send(conn, contentType: "application/octet-stream", body: ipaData)
                } else { conn.cancel() }
            } else {
                conn.cancel()
            }
        }
    }

    private func send(_ conn: NWConnection, contentType: String, body: Data) {
        var header = "HTTP/1.1 200 OK\r\n"
        header += "Content-Type: \(contentType)\r\n"
        header += "Content-Length: \(body.count)\r\n"
        header += "Connection: close\r\n\r\n"
        var resp = Data(header.utf8)
        resp.append(body)
        conn.send(content: resp, completion: .contentProcessed { _ in conn.cancel() })
    }

    private func makeManifest() -> Data {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>items</key>
          <array>
            <dict>
              <key>assets</key>
              <array>
                <dict>
                  <key>kind</key><string>software-package</string>
                  <key>url</key><string>http://127.0.0.1:\(port)/app.ipa</string>
                </dict>
              </array>
              <key>metadata</key>
              <dict>
                <key>bundle-identifier</key><string>\(bundleId)</string>
                <key>bundle-version</key><string>\(version)</string>
                <key>kind</key><string>software</string>
                <key>title</key><string>SigneX Signed App</string>
              </dict>
            </dict>
          </array>
        </dict>
        </plist>
        """
        return Data(xml.utf8)
    }
}

// MARK: - DocumentPicker
struct DocumentPicker: UIViewControllerRepresentable {
    let fileType: FileType
    var onPick: (URL) -> Void
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [fileType.utType], asCopy: true)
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
            guard let src = urls.first else { return }
            let accessed = src.startAccessingSecurityScopedResource()
            defer { if accessed { src.stopAccessingSecurityScopedResource() } }
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let dir = docs.appendingPathComponent("Imported", isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let dst = dir.appendingPathComponent(src.lastPathComponent)
            try? FileManager.default.removeItem(at: dst)
            do {
                try FileManager.default.copyItem(at: src, to: dst)
                onPick(dst)
            } catch {
                onPick(src)
            }
        }
    }
}
