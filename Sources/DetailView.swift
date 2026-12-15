import SwiftUI
import MapKit
import UIKit

struct DetailView: View {
    let u: University
    let coordinate: CLLocationCoordinate2D?
    let approximate: Bool
    let color: Color
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Text(u.name).font(.title2.bold())
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary)
                    }
                }

                HStack(spacing: 8) {
                    tag(u.gosb, color)
                    tag(u.segment, .gray)
                    tag(u.holding, .gray)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Label(u.city, systemImage: "building.2")
                    Label(u.address, systemImage: "mappin.and.ellipse").foregroundStyle(.secondary)
                    if approximate {
                        Text("Положение на карте приблизительное — адрес не найден точно")
                            .font(.caption).foregroundStyle(.orange)
                    }
                }.font(.subheadline)

                HStack(spacing: 10) {
                    stat("Преподаватели", u.teachers, "person.fill")
                    stat("Студенты", u.students, "graduationcap.fill")
                    stat("В Сбере", u.sber, "leaf.fill")
                }

                HStack(spacing: 10) {
                    if let c = coordinate {
                        Link(destination: URL(string: "https://yandex.ru/maps/?rtext=~\(c.latitude),\(c.longitude)&rtt=auto")!) {
                            action("Маршрут", "arrow.triangle.turn.up.right.diamond.fill", filled: true)
                        }
                        Button {
                            let item = MKMapItem(placemark: MKPlacemark(coordinate: c))
                            item.name = u.name
                            item.openInMaps()
                        } label: { action("Apple Карты", "map", filled: false) }
                    }
                    Button {
                        UIPasteboard.general.string = "\(u.city), \(u.address)"
                        copied = true
                    } label: { action(copied ? "Скопировано" : "Адрес", "doc.on.doc", filled: false) }
                }

                Divider()
                VStack(spacing: 0) {
                    row("ГОСБ", u.gosb)
                    row("Сегмент", u.segment)
                    row("Холдинг", u.holding)
                    row("Численность преподавателей", u.teachers.formatted())
                    row("Численность студентов", u.students.formatted())
                    row("Численность в Сбере", u.sber.formatted())
                }
            }
            .padding(20)
        }
    }

    private func tag(_ t: String, _ c: Color) -> some View {
        Text(t).font(.caption.weight(.semibold))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(c.opacity(0.18), in: Capsule())
            .foregroundStyle(c == .gray ? Color.secondary : c)
    }

    private func stat(_ title: String, _ value: Int, _ icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(color)
            Text(value.formatted()).font(.headline)
            Text(title).font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
    }

    private func action(_ title: String, _ icon: String, filled: Bool) -> some View {
        Label(title, systemImage: icon).font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity).padding(.vertical, 12)
            .background(filled ? AnyShapeStyle(Color.blue) : AnyShapeStyle(.quaternary.opacity(0.5)),
                        in: RoundedRectangle(cornerRadius: 12))
            .foregroundStyle(filled ? Color.white : Color.blue)
    }

    private func row(_ k: String, _ v: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                Text(k).foregroundStyle(.secondary)
                Spacer(minLength: 16)
                Text(v).multilineTextAlignment(.trailing)
            }
            .font(.subheadline).padding(.vertical, 10)
            Divider()
        }
    }
}
