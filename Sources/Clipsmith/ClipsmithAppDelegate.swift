import SwiftUI

final class ClipsmithAppDelegate: NSObject, NSApplicationDelegate {
    var shouldAllowTermination: (() -> Bool)?
    var openProject: ((URL) -> Void)? {
        didSet { deliverPendingProject() }
    }
    private var openQueue = ProjectOpenQueue()

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if shouldAllowTermination?() ?? true { return .terminateNow }
        return .terminateCancel
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        openQueue.receive(urls, fileExtension: DocumentController.fileExtension)
        deliverPendingProject()
    }

    private func deliverPendingProject() {
        guard let openProject, let url = openQueue.takePending() else { return }
        openProject(url)
    }
}
