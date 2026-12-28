import XCTest
import SnapshotTesting
@testable import Tracker

final class TrackersViewControllerSnapshotTests: XCTestCase {

    override func setUp() {
        super.setUp()
        clearStoredTrackers()
    }

    func testTrackersViewControllerLight() {
        let viewController = makeMainScreen()
        assertSnapshot(
            of: viewController,
            as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: .light))
        )
    }

    func testTrackersViewControllerDark() {
        let viewController = makeMainScreen()
        assertSnapshot(
            of: viewController,
            as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: .dark))
        )
    }

    private func makeMainScreen() -> UIViewController {
        let tabBarController = TabBarController()
        tabBarController.loadViewIfNeeded()

        if let navigationController = tabBarController.viewControllers?.first as? UINavigationController,
           let trackersViewController = navigationController.viewControllers.first as? TrackersViewController {
            trackersViewController.loadViewIfNeeded()
            trackersViewController.setCurrentDate(Self.fixedDate)
        }

        return tabBarController
    }

    private func clearStoredTrackers() {
        let categoryStore = TrackerCategoryStore()
        let trackerStore = TrackerStore()
        for category in categoryStore.fetchCategories() {
            for tracker in category.trackers {
                trackerStore.deleteTracker(id: tracker.id)
            }
        }
    }

    private static var fixedDate: Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = 15
        return Calendar.current.date(from: components) ?? Date()
    }
}
