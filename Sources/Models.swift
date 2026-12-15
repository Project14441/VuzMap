import Foundation

struct University: Identifiable, Codable, Hashable {
    let id: Int
    let gosb: String
    let name: String
    let city: String
    let address: String
    let segment: String
    let holding: String
    let teachers: Int
    let students: Int
    let sber: Int
    var lat: Double?
    var lon: Double?
}
