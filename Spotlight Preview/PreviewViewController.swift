import SwiftUI
import QuickLook

final class PreviewViewController: UIViewController, QLPreviewingController {
    func preparePreviewOfSearchableItem(identifier: String, queryString: String?) async throws {
        let server = SpotlightServerCache.server(id: identifier)
        let host = UIHostingController(rootView: ServerPreviewView(server: server))
        
        addChild(host)
        host.view.frame = view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(host.view)
        host.didMove(toParent: self)
    }
}
