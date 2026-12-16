import Calagopus
@preconcurrency import CoreSpotlight

extension ServerListVM {
    func indexItems(_ servers: [CalagopusServer]) async {
        let searchableItems = servers.map { server -> CSSearchableItem in
            let attributeSet = CSSearchableItemAttributeSet(contentType: .text)
            attributeSet.title = server.name
            attributeSet.contentDescription = server.description
            attributeSet.identifier = server.id

            return CSSearchableItem(
                uniqueIdentifier: server.id,
                domainIdentifier: "host.bisquit.Bisquit-Host",
                attributeSet: attributeSet
            )
        }

        let index = CSSearchableIndex.default()

        do {
            try await index.deleteAllSearchableItems()
        } catch {
            Logger().error("Error removing items from Spotlight: \(error)")
            return
        }

        do {
            try await index.indexSearchableItems(searchableItems)
        } catch {
            Logger().error("Spotlight indexing error: \(error)")
        }
    }
}
