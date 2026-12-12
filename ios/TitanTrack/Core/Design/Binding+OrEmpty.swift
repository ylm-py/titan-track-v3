import SwiftUI

extension Optional where Wrapped == String {
    /// Lets a text field edit an optional string; an empty field stores nil, so no
    /// empty value is written to Firestore.
    var orEmpty: String {
        get { self ?? "" }
        set { self = newValue.isEmpty ? nil : newValue }
    }
}
