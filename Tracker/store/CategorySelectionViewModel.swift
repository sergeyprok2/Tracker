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
    
    private(set) var selectedCategoryTitle: String?
    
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
