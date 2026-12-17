import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var ipaPath: String = ""
    @State private var status: String = "Выбери IPA"
    @State private var showPicker = false
    @State private var isChecking = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Заголовок
                VStack(spacing: 8) {
                    Image(systemName: "signature")
                        .font(.system(size: 64))
                        .foregroundStyle(.blue)
                    Text("MySigner")
                        .font(.largeTitle)
                        .bold()
                    Text("Подпись IPA на iPhone")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)

                // Статус
                Text(status)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .frame(minHeight: 44)

                // Кнопки
                VStack(spacing: 12) {
                    Button {
                        showPicker = true
                    } label: {
                        Label("Выбрать IPA", systemImage: "doc.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Button {
                        checkIPA()
                    } label: {
                        Label("Проверить IPA", systemImage: "checkmark.shield")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .disabled(ipaPath.isEmpty || isChecking)

                    Button {
                        showVersion()
                    } label: {
                        Label("Версия ядра", systemImage: "info.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding(.horizontal)

                Spacer()
            }
            .sheet(isPresented: $showPicker) {
                DocumentPicker { url in
                    ipaPath = url.path
                    status = "IPA выбран: \(url.lastPathComponent)"
                }
            }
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
