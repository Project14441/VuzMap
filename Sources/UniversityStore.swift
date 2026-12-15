import Foundation
import MapKit

/// Загружает вузы из universities.json и определяет координаты по адресу (MapKit).
/// Найденные координаты кэшируются, повторные запуски мгновенные.
@MainActor
final class UniversityStore: ObservableObject {
    @Published private(set) var items: [University] = []
    @Published private(set) var coords: [Int: CLLocationCoordinate2D] = [:]
    @Published private(set) var approximate: Set<Int> = []
    @Published private(set) var isLoading = false

    private let cacheName = "geocache.v1"
    private var cache: [String: [Double]]

    init() {
        cache = (UserDefaults.standard.dictionary(forKey: cacheName) as? [String: [Double]]) ?? [:]
        guard let url = Bundle.main.url(forResource: "universities", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([University].self, from: data) else { return }
        items = list
        Task { await geocodeAll() }
    }

    var gosbs: [String] {
        var seen = Set<String>()
        return items.map(\.gosb).filter { seen.insert($0).inserted }
    }

    func geocodeAll() async {
        isLoading = true
        for u in items {
            if let lat = u.lat, let lon = u.lon {
                coords[u.id] = CLLocationCoordinate2D(latitude: lat, longitude: lon)
                continue
            }
            let key = "\(u.name)|\(u.city)|\(u.address)"
            if let c = cache[key], c.count == 2 {
                coords[u.id] = CLLocationCoordinate2D(latitude: c[0], longitude: c[1])
                continue
            }
            let (coord, precise) = await geocode(u)
            guard let coord else { continue }
            coords[u.id] = coord
            if precise {
                cache[key] = [coord.latitude, coord.longitude]
                UserDefaults.standard.set(cache, forKey: cacheName)
            } else {
                approximate.insert(u.id)
            }
            try? await Task.sleep(nanoseconds: 250_000_000)
        }
        isLoading = false
    }

    /// 1) «вуз, город»  2) «город, адрес»  3) центр города (приблизительно, с небольшим смещением)
    private func geocode(_ u: University) async -> (CLLocationCoordinate2D?, Bool) {
        let queries = ["\(u.name), \(u.city)", "\(u.city), \(u.address)", u.city]
        for (i, q) in queries.enumerated() {
            let req = MKLocalSearch.Request()
            req.naturalLanguageQuery = q
            guard let resp = try? await MKLocalSearch(request: req).start(),
                  let item = resp.mapItems.first else { continue }
            var c = item.placemark.coordinate
            let precise = i < 2
            if !precise {
                let a = Double(u.id) * 2.4
                c.latitude += 0.012 * sin(a)
                c.longitude += 0.012 * cos(a)
            }
            return (c, precise)
        }
        return (nil, false)
    }
}
