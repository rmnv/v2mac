import Foundation
import Testing

@Suite @MainActor
struct SettingsResetTests {
    /// A new setting must be added to a tab's reset list, or to the kept list on purpose.
    @Test func everySettingIsResetOrKept() {
        let reset = Set(SettingsTab.allCases.flatMap(Prefs.resetKeys))
        let forgotten = Set(Prefs.backupKeys).subtracting(reset).subtracting(Prefs.keptOnReset)
        #expect(forgotten.isEmpty, "\(forgotten.sorted())")
        #expect(reset.isDisjoint(with: Prefs.keptOnReset))
    }

    @Test func resetFallsBackToTheDefault() {
        Prefs.registerDefaults()
        UserDefaults.standard.set(9999, forKey: "proxyPort")
        for key in Prefs.resetKeys(.proxy) { UserDefaults.standard.removeObject(forKey: key) }
        #expect(Prefs.port == Prefs.defaultPort)
    }

    @Test func subscriptionHWIDUsesTheProviderFormatAndStaysDeviceLocal() {
        let defaults = UserDefaults.standard
        let oldHWID = defaults.string(forKey: "subscriptionHWID")
        let oldEnabled = defaults.object(forKey: "sendSubscriptionHWID")
        defer {
            if let oldHWID { defaults.set(oldHWID, forKey: "subscriptionHWID") }
            else { defaults.removeObject(forKey: "subscriptionHWID") }
            if let oldEnabled { defaults.set(oldEnabled, forKey: "sendSubscriptionHWID") }
            else { defaults.removeObject(forKey: "sendSubscriptionHWID") }
        }

        #expect(Prefs.validSubscriptionHWID("4139def9-6877-4771-b313-49e3119ba158"))
        #expect(Prefs.validSubscriptionHWID("MacDevice=123"))
        #expect(!Prefs.validSubscriptionHWID("short"))
        #expect(!Prefs.validSubscriptionHWID("not_valid_because_of_underscores"))

        defaults.set(true, forKey: "sendSubscriptionHWID")
        Prefs.subscriptionHWID = "4139def9-6877-4771-b313-49e3119ba158"
        #expect(Prefs.subscriptionIdentityHeaders["x-hwid"] == "4139def9-6877-4771-b313-49e3119ba158")
        #expect(!Prefs.backupKeys.contains("subscriptionHWID"))

        Prefs.subscriptionHWID = "invalid value"
        #expect(Prefs.subscriptionIdentityHeaders.isEmpty)
    }
}
