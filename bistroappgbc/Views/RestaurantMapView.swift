import SwiftUI
import MapKit

struct RestaurantMapView: View {

    struct Place: Identifiable {
        let id = UUID()
        let name: String
        let coordinate: CLLocationCoordinate2D
    }

    private let place = Place(
        name: "BistroApp Downtown",
        coordinate: CLLocationCoordinate2D(latitude: 43.6485, longitude: -79.3817)
    )

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 43.6485, longitude: -79.3817),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )

    var body: some View {
        NavigationStack {
            Map(coordinateRegion: $region, annotationItems: [place]) { item in
                MapMarker(coordinate: item.coordinate, tint: .red)
            }
            .navigationTitle("Find Us")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
