import SwiftUI

/// Sheet where the user types a latitude and a longitude.
struct CoordinatesForm: View {
    let onUse: (Double, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var latitude = ""
    @State private var longitude = ""

    private var parsed: (Double, Double)? {
        guard let lat = Double(latitude), let lon = Double(longitude) else { return nil }
        return (lat, lon)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("coordinates.latitude", text: $latitude)
                    .keyboardType(.numbersAndPunctuation)
                TextField("coordinates.longitude", text: $longitude)
                    .keyboardType(.numbersAndPunctuation)
            }
            .navigationTitle("coordinates.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("coordinates.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("coordinates.use") {
                        if let (lat, lon) = parsed {
                            onUse(lat, lon)
                            dismiss()
                        }
                    }
                    .disabled(parsed == nil)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
