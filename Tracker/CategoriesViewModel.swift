import Foundation

final class CategoriesViewModel {

    var onCategoriesChanged: (() -> Void)?
    var onCategorySelected: ((String) -> Void)?

    private let store: TrackerCategoryStore
    private var titles: [String] = []
    private(set) var selectedTitle: String?

    var numberOfCategories: Int {
        titles.count
    }

    var isEmpty: Bool {
        titles.isEmpty
    }

    init(store: TrackerCategoryStore = TrackerCategoryStore(), selectedTitle: String?) {
        self.store = store
        self.selectedTitle = selectedTitle
        store.delegate = self
        loadCategories()
    }

    func loadCategories() {
        titles = store.fetchCategories().map(\.title)
        onCategoriesChanged?()
    }

    func title(at index: Int) -> String {
        titles[index]
    }

    func isSelected(at index: Int) -> Bool {
        titles[index] == selectedTitle
    }

    func selectCategory(at index: Int) {
        let title = titles[index]
        selectedTitle = title
        onCategoriesChanged?()
        onCategorySelected?(title)
    }
}

extension CategoriesViewModel: TrackerCategoryStoreDelegate {
    func storeDidUpdate() {
        loadCategories()
    }
}
