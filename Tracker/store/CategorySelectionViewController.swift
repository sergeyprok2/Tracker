//
//  CategorySelectionViewController.swift
//  Tracker
//
//

import UIKit

  //  контроллер экрана выбора категории
final class CategorySelectionViewController: UIViewController {
    
    private let viewModel: CategorySelectionViewModel

    var onCategorySelected: ((String) -> Void)?

    
    // Общий скругленный контейнер-подложка для всей таблицы с днями недели
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .backgroundDay
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let categoryRowHeight: CGFloat = 75 // высота одной строки.
    private lazy var containerHeightConstraint = containerView.heightAnchor.constraint(equalToConstant: 0) // желаемая высота списка.

    // Таблица для отображения списка категорий
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.isScrollEnabled = true // скролл нужен
        table.rowHeight = categoryRowHeight // все строки по 75 pt.
        table.estimatedRowHeight = 0 // используем заданную высоту без оценки.
        table.delegate = self
        table.dataSource = self
        table.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.identifier)
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    // Кнопка «Добавить категорию» в нижней части экрана для подтверждения выбора
    private lazy var addButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Добавить категорию", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(didTapAddButton), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // картинка и текст для пустого списка.
    private lazy var emptyStateView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "trackers_placeholder"))
        imageView.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = "Привычки и события можно\nобъединить по смыслу"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .blackDay
        label.textAlignment = .center
        label.numberOfLines = 0

        let stackView = UIStackView(arrangedSubviews: [imageView, label])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 8
        stackView.isHidden = true
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80)
        ])

        return stackView
    }()

    
    // Добавлено: инициализаторы экрана выбора категории.
    init(selectedCategoryTitle: String?) {
        viewModel = CategorySelectionViewModel(selectedCategoryTitle: selectedCategoryTitle)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
//        view.backgroundColor = .white

        // Установка нативного заголовка в Navigation Bar
        title = "Категория"
//        navigationController?.navigationBar.prefersLargeTitles = false
        

        setupSubviews()
        setupConstraints()
        
        bindViewModel()
        
        do {
            try viewModel.loadCategories()
        } catch {
            print("Ошибка загрузки категорий: \(error)")
        }
    }
    
    @objc private func didTapAddButton() {
        let createCategoryVC = CreateCategoryViewController()

        createCategoryVC.onCategoryCreated = { [weak self] title in
            guard let self else { return }

            do {
                try self.viewModel.createCategory(title: title)
            } catch {
                print("Ошибка создания категории: \(error)")
            }
        }

        let navController = UINavigationController(rootViewController: createCategoryVC)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }

    
    // MARK: - Private Methods

    // Добавление контейнера таблицы и кнопки на экран
    private func setupSubviews() {
        view.addSubview(containerView)
        containerView.addSubview(tableView)
        view.addSubview(addButton)
        setupEmptyState() // размещаем заглушку отдельно от таблицы.

    }
    
    // располагаем заглушку по центру области над кнопкой.
    private func setupEmptyState() {
        let emptyStateArea = UILayoutGuide()
        view.addLayoutGuide(emptyStateArea)
        view.addSubview(emptyStateView)

        NSLayoutConstraint.activate([
            emptyStateArea.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyStateArea.bottomAnchor.constraint(equalTo: addButton.topAnchor),
            emptyStateArea.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            emptyStateArea.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            emptyStateView.centerXAnchor.constraint(equalTo: emptyStateArea.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: emptyStateArea.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(greaterThanOrEqualTo: emptyStateArea.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(lessThanOrEqualTo: emptyStateArea.trailingAnchor)
        ])
    }


    // Настройка констрейнтов элементов экрана расписания
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Контейнер с таблицей дней недели под навигационным баром
            containerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(lessThanOrEqualTo: addButton.topAnchor, constant: -16),  // низ может быть выше
            containerHeightConstraint, // желаемая высота подложки.


            // Таблица заполняет весь контейнер целиком
            tableView.topAnchor.constraint(equalTo: containerView.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),

            // Нижняя кнопка «Готово» с привязкой к безопасной зоне экрана
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func bindViewModel() {
        viewModel.onCategoriesChanged = { [weak self] in
            guard let self else { return } // Добавлено: дальше используем контроллер напрямую.

            self.containerHeightConstraint.constant = CGFloat(self.viewModel.numberOfCategories) * self.categoryRowHeight // pojвысота по числу строк.
            self.emptyStateView.isHidden = self.viewModel.numberOfCategories > 0 //показываем только при нуле категорий.

            self.tableView.reloadData() // обновляем таблицу после пересчёта высоты.
        }

        viewModel.onCategorySelected = { [weak self] title in
            self?.onCategorySelected?(title)
            self?.dismiss(animated: true)
        }
    }

}
extension CategorySelectionViewController: UITableViewDataSource {
    
    // Количество строк в таблице соответствует количеству категорий
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfCategories
    }
    
    // Конфигурация ячейки для каждой категории
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let title = viewModel.categoryTitle(at: indexPath.row) else {
            return UITableViewCell()
        }
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.identifier, for: indexPath) as? CategoryCell else {
            return UITableViewCell()
        }

        let isSelected = viewModel.selectedCategoryTitle == title
        let showsSeparator = indexPath.row < viewModel.numberOfCategories - 1 // у последней строки линии нет.
        cell.configure(with: title, isSelected: isSelected, showsSeparator: showsSeparator) // Изменено.

        return cell
    }

}

extension CategorySelectionViewController: UITableViewDelegate {
    
    // метод, который таблица вызывает при нажатии на строку
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.selectCategory(at: indexPath.row)
    }
}
