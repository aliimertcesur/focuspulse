import FocusPulseCore
import XCTest

final class FocusPulseSetupTests: XCTestCase {
    func testPackageConfiguration() {
        XCTAssertEqual(FocusPulseInfo.appName, "FocusPulse")
        XCTAssertEqual(FocusPulseInfo.version, "1.0.0")
    }
}
