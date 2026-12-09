import SwiftUI

/// Sheet where the user types a latitude and a longitude.
struct CoordinatesForm: View {
    let onUse: (Double, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var latitude = ""
    @State private var longitude = ""

    private var parsed: (Double, Double)? {
        guard let lat = number(latitude), let lon = number(longitude) else { return nil }
        return (lat, lon)
    }

    /// Accepts both "12.5" and "12,5", since many keyboards type a decimal comma.
    private func number(_ text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: "."))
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
