import Foundation

public enum AppConfig {
    /// Change this to your own App Group if you use another bundle ID.
    public static let appGroupID = "group.com.mewpet.app"
    public static let stateKey = "mewpet.state.v1"
    public static let snapshotKey = "mewpet.snapshot.v1"
    public static let activityIDKey = "mewpet.activity.id"
}

/// Finds the App Group that this process is really allowed to use.
///
/// A build signed in Xcode uses `AppConfig.appGroupID` as is. Free Apple ID
/// installers (SideStore, AltStore, iloader) cannot register that exact name,
/// so they register a renamed copy (for example
/// `group.com.mewpet.app.ABC123`) and write it into the `ALTAppGroups` key of
/// the app's Info.plist. The widget extension also checks the containing app's
/// Info.plist, because the installer may write the key only there.
public enum AppGroup {
    /// The shared group name that works in this process, or nil when the app
    /// was signed without an App Group.
    public static func resolvedID(bundle: Bundle = .main) -> String? {
        for candidate in candidateIDs(bundle: bundle) where isEntitled(candidate) {
            return candidate
        }
        return nil
    }

    /// Defaults backed by the shared container, or standard defaults when no
    /// App Group is available.
    public static func sharedDefaults(bundle: Bundle = .main) -> UserDefaults {
        if let id = resolvedID(bundle: bundle), let defaults = UserDefaults(suiteName: id) {
            return defaults
        }
        return .standard
    }

    static func candidateIDs(bundle: Bundle) -> [String] {
        var bundles: [Bundle] = [bundle]
        if bundle.bundleURL.pathExtension == "appex" {
            let appURL = bundle.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
            if let appBundle = Bundle(url: appURL) {
                bundles.append(appBundle)
            }
        }

        var ids: [String] = []
        for source in bundles {
            if let groups = source.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] {
                ids.append(contentsOf: groups)
            }
        }
        ids.append(AppConfig.appGroupID)

        var seen = Set<String>()
        let valid = ids.filter { $0.hasPrefix("group.") && seen.insert($0).inserted }
        // Prefer our own group or a renamed copy of it (`<original>.<suffix>`).
        let preferred = AppConfig.appGroupID
        let matching = valid.filter { $0 == preferred || $0.hasPrefix(preferred + ".") }
        let rest = valid.filter { !matching.contains($0) }
        return matching + rest
    }

    /// True when the code signature grants this group to the current process.
    static func isEntitled(_ id: String) -> Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id) != nil
    }
}

/// Storage shared between the app and the widget extension through the App
/// Group. Falls back to standard defaults when the group is not available.
public struct PetRepository {
    private let defaults: UserDefaults

    public init(suiteName: String? = nil) {
        if let suiteName {
            self.defaults = UserDefaults(suiteName: suiteName) ?? .standard
        } else {
            self.defaults = AppGroup.sharedDefaults()
        }
    }

    public func loadState(now: Date = Date()) -> PetState {
        guard let data = defaults.data(forKey: AppConfig.stateKey) else {
            return PetState.fresh(now: now)
        }
        if let state = try? JSONDecoder().decode(PetState.self, from: data) {
            return state
        }
        return PetState.fresh(now: now)
    }

    public func saveState(_ state: PetState) {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: AppConfig.stateKey)
        }
    }

    public func loadSnapshot(now: Date = Date()) -> PetSnapshot {
        if let data = defaults.data(forKey: AppConfig.snapshotKey),
           let snapshot = try? JSONDecoder().decode(PetSnapshot.self, from: data) {
            return snapshot
        }
        return PetSimulation.makeSnapshot(from: loadState(now: now), at: now)
    }

    public func saveSnapshot(_ snapshot: PetSnapshot) {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: AppConfig.snapshotKey)
        }
    }
}
