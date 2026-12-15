import SwiftUI
import MapKit

private let palette: [Color] = [.green, .blue, .orange, .purple, .red, .teal, .pink, .indigo]

struct ContentView: View {
    @StateObject private var store = UniversityStore()
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(center: .init(latitude: 46.5, longitude: 41.0),
                           span: .init(latitudeDelta: 8, longitudeDelta: 8)))
    @State private var selected: University?
    @State private var query = ""
    @State private var gosbFilter: String?
    @FocusState private var searchFocused: Bool

    private var filtered: [University] {
        store.items.filter { u in
            (gosbFilter == nil || u.gosb == gosbFilter) &&
            (query.isEmpty
             || u.name.localizedCaseInsensitiveContains(query)
             || u.city.localizedCaseInsensitiveContains(query)
             || u.address.localizedCaseInsensitiveContains(query))
        }
    }

    private func color(for u: University) -> Color {
        let i = store.gosbs.firstIndex(of: u.gosb) ?? 0
        return palette[i % palette.count]
    }

    var body: some View {
        Map(position: $position) {
            ForEach(filtered) { u in
                if let c = store.coords[u.id] {
                    Annotation("", coordinate: c, anchor: .bottom) {
                        PinView(color: color(for: u), selected: selected?.id == u.id)
                            .onTapGesture { select(u) }
                    }
                }
            }
        }
        .mapControls { MapCompass(); MapScaleView() }
        .safeAreaInset(edge: .top) { topBar }
        .overlay(alignment: .bottomTrailing) { fitButton }
        .sheet(item: $selected) { u in
            DetailView(u: u,
                       coordinate: store.coords[u.id],
                       approximate: store.approximate.contains(u.id),
                       color: color(for: u))
                .presentationDetents([.fraction(0.4), .large])
                .presentationBackgroundInteraction(.enabled(upThrough: .fraction(0.4)))
                .presentationDragIndicator(.visible)
        }
        .onChange(of: store.isLoading) { _, loading in
            if !loading && selected == nil { fitAll() }
        }
    }

    // MARK: верхняя панель

    private var topBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Поиск вуза, города, адреса", text: $query)
                    .focused($searchFocused)
                    .submitLabel(.search)
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
                if store.isLoading { ProgressView() }
            }
            .padding(12)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))

            if searchFocused && !query.isEmpty {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(filtered.prefix(8)) { u in
                            Button { select(u) } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(u.name).font(.subheadline).foregroundStyle(.primary)
                                        .multilineTextAlignment(.leading)
                                    Text(u.city).font(.caption).foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 8).padding(.horizontal, 12)
                            }
                            Divider()
                        }
                    }
                }
                .frame(maxHeight: 300)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        chip("Все", active: gosbFilter == nil, tint: .gray) { gosbFilter = nil }
                        ForEach(store.gosbs, id: \.self) { g in
                            let tint = palette[(store.gosbs.firstIndex(of: g) ?? 0) % palette.count]
                            chip(g, active: gosbFilter == g, tint: tint) { gosbFilter = g }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 12).padding(.top, 4).padding(.bottom, 6)
    }

    private func chip(_ title: String, active: Bool, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.footnote.weight(.medium))
                .padding(.horizontal, 12).padding(.vertical, 7)
                .foregroundStyle(active ? .white : .primary)
                .background(active ? AnyShapeStyle(tint) : AnyShapeStyle(.regularMaterial), in: Capsule())
        }
    }

    private var fitButton: some View {
        Button { fitAll() } label: {
            Image(systemName: "scope").font(.title3)
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: Circle())
        }
        .padding(.trailing, 12).padding(.bottom, selected == nil ? 32 : 330)
    }

    // MARK: действия

    private func select(_ u: University) {
        query = ""; searchFocused = false
        selected = u
        if let c = store.coords[u.id] {
            withAnimation(.easeInOut(duration: 0.6)) {
                position = .region(MKCoordinateRegion(
                    center: .init(latitude: c.latitude - 0.003, longitude: c.longitude),
                    span: .init(latitudeDelta: 0.012, longitudeDelta: 0.012)))
            }
        }
    }

    private func fitAll() {
        let pts = filtered.compactMap { store.coords[$0.id] }.map(MKMapPoint.init)
        guard !pts.isEmpty else { return }
        var rect = MKMapRect.null
        for p in pts { rect = rect.union(MKMapRect(origin: p, size: MKMapSize(width: 0, height: 0))) }
        let pad = max(rect.width, rect.height, 20_000) * 0.25
        withAnimation { position = .rect(rect.insetBy(dx: -pad, dy: -pad)) }
    }
}

struct PinView: View {
    let color: Color
    let selected: Bool
    var body: some View {
        ZStack {
            Circle().fill(color).frame(width: selected ? 42 : 32, height: selected ? 42 : 32)
            Image(systemName: "graduationcap.fill")
                .font(.system(size: selected ? 19 : 14)).foregroundStyle(.white)
        }
        .overlay(Circle().stroke(.white, lineWidth: 2))
        .shadow(radius: 3)
        .animation(.spring(duration: 0.25), value: selected)
    }
}
