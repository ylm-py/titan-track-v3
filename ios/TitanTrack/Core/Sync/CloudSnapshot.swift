/// One message from the cloud about the user's document.
enum CloudSnapshot {
    /// - Parameter isFromCache: the copy kept on this phone, which can be old.
    case data(AppState, isFromCache: Bool)
    /// There is no document. From the cache this only means "not known yet".
    case missing(isFromCache: Bool)
    case unreadable(any Error)
    case failed(any Error)
}
