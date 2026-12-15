//
//  FiltersViewController.swift
//  Tracker
//

import UIKit

/// Протокол для передачи выбранного фильтра на главный экран
protocol FiltersViewControllerDelegate: AnyObject {
    func didChooseFilter(_ filter: TrackerFilter)
}

/// Модальный экран со списком фильтров трекеров
final class FiltersViewController: UIViewController {
    // MARK: - Properties

    weak var delegate: FiltersViewControllerDelegate?

    // MARK: - Private Properties

    // Фильтр, который был выбран на главном экране до открытия этого списка
    private let currentFilter: TrackerFilter

    // Рабочая копия выбора: меняется при нажатии на строку, применяется после закрытия экрана
    private var selectedFilter: TrackerFilter

    // Высота одной строки списка
    private let filterRowHeight: CGFloat = 75

    // MARK: - UI Components

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .backgroundDay
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.isScrollEnabled = false
        table.rowHeight = filterRowHeight
        table.estimatedRowHeight = 0
        table.delegate = self
        table.dataSource = self
        table.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.identifier)
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()

    // MARK: - Initialization

    /// Принимает текущий фильтр, чтобы отметить его галочкой при открытии
    init(currentFilter: TrackerFilter) {
        self.currentFilter = currentFilter
        self.selectedFilter = currentFilter
        super.init(nibName: nil, bundle: nil)
    }

    // Обязательный инициализатор при добавлении своего init (сториборды не используются)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .whiteDay
        title = NSLocalizedString("filters.title", comment: "") // заголовок шторки использует тот же перевод, что и кнопка.
        navigationController?.navigationBar.prefersLargeTitles = false

        setupSubviews()
        setupConstraints()
    }

    // MARK: - Private Methods

    private func setupSubviews() {
        view.addSubview(containerView)
        containerView.addSubview(tableView)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            containerView.heightAnchor.constraint(equalToConstant: filterRowHeight * CGFloat(TrackerFilter.allCases.count)),

            tableView.topAnchor.constraint(equalTo: containerView.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension FiltersViewController: UITableViewDataSource, UITableViewDelegate {
    // Четыре строки — по количеству вариантов фильтра
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        TrackerFilter.allCases.count
    }

    // Заполняем строку названием фильтра; галочка только для «Завершённые» и «Незавершённые»
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.identifier, for: indexPath) as? CategoryCell else {
            return UITableViewCell()
        }
        let filter = TrackerFilter.allCases[indexPath.row]
        let isMarked = filter == currentFilter && filter != .all && filter != .today
        cell.configure(with: filter.title, isSelected: isMarked, showsSeparator: indexPath.row < TrackerFilter.allCases.count - 1)
        return cell
    }

    // По нажатию на строку запоминаем выбор и закрываем экран
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedFilter = TrackerFilter.allCases[indexPath.row]
        delegate?.didChooseFilter(selectedFilter)
        dismiss(animated: true)
    }
}


