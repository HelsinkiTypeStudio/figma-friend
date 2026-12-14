import AppKit
import UniformTypeIdentifiers

enum Dialogs {
    /// Asks whether a plugin may use Figma Friend. Websites can reach localhost too,
    /// so the key is only handed out after you say yes.
    static func askToPair(plugin: String, completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.messageText = "Allow “\(plugin)” to use Figma Friend?"
            alert.informativeText = "Only allow this if you just started this plugin in Figma. It lets the plugin read the font files installed on this Mac and save files into your Downloads folder."
            alert.addButton(withTitle: "Allow")
            alert.addButton(withTitle: "Don’t Allow")
            alert.window.level = .floating
            completion(alert.runModal() == .alertFirstButtonReturn)
        }
    }

    /// Shows a save dialog with the name filled in and the last folder used, then writes the file.
    /// The file's contents come from `data`, which may still be working (making the PDF smaller)
    /// while the dialog is open.
    static func save(name: String, data: @escaping (@escaping (Data) -> Void) -> Void,
                     completion: @escaping ([String: Any]) -> Void) {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let panel = NSSavePanel()
            panel.nameFieldStringValue = name
            panel.canCreateDirectories = true
            panel.level = .floating
            if name.lowercased().hasSuffix(".pdf") { panel.allowedContentTypes = [.pdf] }
            if let folder = Settings.lastSaveFolder { panel.directoryURL = folder }
            guard panel.runModal() == .OK, let url = panel.url else {
                return completion(["cancelled": true])
            }
            Settings.lastSaveFolder = url.deletingLastPathComponent()
            data { bytes in
                do {
                    try bytes.write(to: url, options: .atomic)
                    Log.write("saved \(url.path) (\(bytes.count) bytes)")
                    completion(["saved": url.path, "bytes": bytes.count])
                } catch {
                    completion(["error": "could not save: \(error.localizedDescription)"])
                }
            }
        }
    }

    /// Asks for the proof-book folder of a font family. `nil` when cancelled.
    static func chooseProofbook(family: String, current: URL?, completion: @escaping (URL?) -> Void) {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let panel = NSOpenPanel()
            panel.message = "Choose the proof-book folder for \(family)"
            panel.prompt = "Choose"
            panel.canChooseDirectories = true
            panel.canChooseFiles = false
            panel.allowsMultipleSelection = false
            panel.canCreateDirectories = false
            panel.level = .floating
            if let c = current { panel.directoryURL = c.deletingLastPathComponent() }
            completion(panel.runModal() == .OK ? panel.url : nil)
        }
    }
}
