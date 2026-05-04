import Foundation
import CoreLocation

/// Monitors geofences around assigned properties for automatic time tracking.
/// Per spec: 100m radius, max 20 active, geofence entry is the only valid clock-in trigger.
@MainActor
final class GeofenceService: NSObject, ObservableObject, CLLocationManagerDelegate {
    static var isTestMode = true

    @Published var currentPropertyId: UUID?
    @Published var isOnsite = false
    @Published var isTraveling = false
    @Published var currentLocation: CLLocation?

    private let locationManager = CLLocationManager()
    private var monitoredProperties: [UUID: CLCircularRegion] = [:]
    private var activeTimeEntry: TimeEntry?
    private var lastDepartureTime: Date?

    private let geofenceRadius: CLLocationDistance = 100

    override init() {
        super.init()
        guard !Self.isTestMode else { return }
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
    }

    func requestPermissions() {
        guard !Self.isTestMode else { return }
        locationManager.requestAlwaysAuthorization()
    }

    /// Register geofences for today's assigned properties (max 20 per iOS limits)
    func monitorProperties(_ properties: [(id: UUID, latitude: Double, longitude: Double)]) {
        guard !Self.isTestMode else { return }
        for region in locationManager.monitoredRegions {
            locationManager.stopMonitoring(for: region)
        }
        monitoredProperties.removeAll()

        for property in properties.prefix(20) {
            let center = CLLocationCoordinate2D(
                latitude: property.latitude,
                longitude: property.longitude
            )
            let region = CLCircularRegion(
                center: center,
                radius: geofenceRadius,
                identifier: property.id.uuidString
            )
            region.notifyOnEntry = true
            region.notifyOnExit = true

            locationManager.startMonitoring(for: region)
            monitoredProperties[property.id] = region
        }

        locationManager.startUpdatingLocation()
    }

    /// Clock in at a property (geofence-triggered, tech confirms with one tap)
    func clockIn(propertyId: UUID, technicianId: UUID) {
        guard let location = currentLocation else { return }

        activeTimeEntry = TimeEntry(
            id: UUID(),
            technicianId: technicianId,
            propertyId: propertyId,
            clockInAt: Date(),
            clockOutAt: nil,
            durationSeconds: nil,
            clockInLat: location.coordinate.latitude,
            clockInLong: location.coordinate.longitude,
            clockOutLat: nil,
            clockOutLong: nil,
            entryType: .geofence,
            notes: nil
        )

        isOnsite = true
        currentPropertyId = propertyId
    }

    /// Clock out — records GPS at clock-out
    func clockOut() {
        guard activeTimeEntry != nil else { return }
        let location = currentLocation

        activeTimeEntry?.clockOutAt = Date()
        activeTimeEntry?.clockOutLat = location?.coordinate.latitude
        activeTimeEntry?.clockOutLong = location?.coordinate.longitude

        if let entry = activeTimeEntry {
            let duration = Int((entry.clockOutAt ?? Date()).timeIntervalSince(entry.clockInAt))
            activeTimeEntry?.durationSeconds = duration
        }

        // TODO: Save to Supabase
        activeTimeEntry = nil
        isOnsite = false
        currentPropertyId = nil
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard let propertyId = UUID(uuidString: region.identifier) else { return }
        Task { @MainActor in
            self.currentPropertyId = propertyId
            self.isOnsite = true
            self.isTraveling = false
            // Push notification: "You've arrived at [Member Name]'s home. Tap to start your visit."
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        Task { @MainActor in
            self.lastDepartureTime = Date()
            self.isOnsite = false
            self.isTraveling = true
            // If away < 15 min and returns: clock resumes seamlessly
            // If away > 15 min: prompt "Did you complete your visit?"
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            self.currentLocation = location
        }
    }
}
