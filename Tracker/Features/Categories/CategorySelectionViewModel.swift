//
//  CategorySelectionViewModel.swift
//  Tracker
//

//

import Foundation

final class CategorySelectionViewModel {
    
    var onCategoriesChanged: (() -> Void)?
    
    var onCategorySelected: ((String) -> Void)?
    
    private let categoryStore = TrackerCategoryStore()
    
    private(set) var categoryTitles: [String] = []
    
    private var selectedCategoryTitle: String?
    
    var numberOfCategories: Int {
        return categoryTitles.count
    }
    
    init(selectedCategoryTitle: String?) { 
        self.selectedCategoryTitle = selectedCategoryTitle
    }
    
    func loadCategories() throws {
        categoryTitles = try categoryStore.fetchCategoryTitles()
        onCategoriesChanged?()
    }
    
    func categoryTitle(at: Int) -> String? {
        if categoryTitles.indices.contains(at) {
            return categoryTitles[at]
        } else {
            return nil
        }
    }
    
    // подготовка готовых данных для строки таблицы по индексу.
    func row(at index: Int) -> (title: String, isSelected: Bool, showsSeparator: Bool)? {
        guard let title = categoryTitle(at: index) else { return nil }
        let isSelected = selectedCategoryTitle == title
        let showsSeparator = index < categoryTitles.count - 1
        return (title: title, isSelected: isSelected, showsSeparator: showsSeparator)
    }

    
    func selectCategory(at: Int) {
        guard let title = categoryTitle(at: at) else {return}
        selectedCategoryTitle = title
        onCategorySelected?(title)
    }
    
    func createCategory(title: String) throws {
        try categoryStore.createCategory(title: title)
        try loadCategories()
    }

}
