//
//  TrackersViewController.swift
//  Tracker
//

import UIKit
import AppMetricaCore

/// Главный экран «Трекеры»: отображает коллекцию карточек привычек и событий по категориям, поиск, выбор даты, заглушку и работу со сторами Core Data
final class TrackersViewController: UIViewController {
    // MARK: - Private Properties

    // Список категорий и вложенных в них трекеров
    private var categories: [TrackerCategory] = []

    // Список выполненных трекеров
    private var completedTrackers: [TrackerRecord] = []

    // Текущая выбранная дата
    private var currentDate: Date = Date() {
        didSet { // при любой смене даты обновляем надпись на кнопке календаря
            datePicker.date = currentDate // синхронизируем пикер с новой датой, чтобы на кнопке была правильная надпись
        }
    }

    // Отфильтрованные категории, которые реально показываются на экране.
    private var visibleCategories: [TrackerCategory] = []
    
    // Текущий выбранный фильтр трекеров (по умолчанию показываются все трекеры)
    private var currentFilter: TrackerFilter = .all


    private let cellIdentifier = "cell"

    // Контроллер поисковой строки.
    private let searchController = UISearchController(searchResultsController: nil)
    private let analyticsService: AnalyticsServiceProtocol = AnalyticsService() // Контроллер обращается к сервису через протокол.
    private let trackerStore = TrackerStore()
    private let trackerRecordStore = TrackerRecordStore()

    // Две колонки, боковые отступы 16, промежуток 8.
    private let params = GeometricParams(cellCount: 2, leftInset: 16, rightInset: 16, cellSpacing: 8)

    // MARK: - UI Components

    // Коллекция для отображения категорий и карточек трекеров
    private var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        let originalBackgroundColor = collectionView.backgroundColor ?? .systemBackground // Запоминаем исходный фон UIKit.

        collectionView.backgroundColor = UIColor { traits in // UIKit выбирает фон по текущей теме.
            if traits.userInterfaceStyle == .dark {
                return .clear // В тёмной теме виден фон экрана под списком.
            }
            return originalBackgroundColor // В светлой теме используем прежний фон списка.
        }
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 66, right: 0)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    // календарь вынесен в свойство, чтобы менять дату из кода (для фильтра «Трекеры на сегодня»)
    private lazy var datePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.locale = Locale(identifier: "ru_RU") // цифровой формат даты (08.11.2026) как в макете
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        datePicker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
        return datePicker
    }()

    // Картинка-заглушка при отсутствии трекеров
    private lazy var placeholderImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "trackers_placeholder")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    // заголовок заглушки теперь задаётся программно — «Что будем отслеживать?» или «Ничего не найдено»
    private lazy var placeholderLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(named: "Black [day]")
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    // Контейнер, объединяющий картинку и текст заглушки
    private lazy var placeholderContainerView: UIView = {
        let containerView = UIView()
        containerView.addSubview(placeholderImageView)
        containerView.addSubview(placeholderLabel)
        containerView.clipsToBounds = true
        containerView.translatesAutoresizingMaskIntoConstraints = false
        return containerView
    }()

    // Плавающая синяя кнопка «Фильтры» внизу экрана
    private lazy var filtersButton: UIButton = {
        let button = UIButton()
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .regular)
        button.setTitle(NSLocalizedString("filters.title", comment: ""), for: .normal) // подпись кнопки берём из переводов.
        button.setTitleColor(.whiteDay, for: .normal)
        button.backgroundColor = .blue1
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(didTapFiltersButton), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // MARK: - Initialization

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return .whiteNight // Берём #1A1B22 из ассета White [night].
            }
            return .whiteDay // Светлый фон оставляем без изменений.
        }

        setupNavigationBar()
        setupSubviews()
        setupConstraints()

        collectionView.dataSource = self
        collectionView.delegate = self

        // Регистрация кастомной ячейки
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: cellIdentifier)
        // Регистрация заголовка категории
        collectionView.register(TrackerCategoryHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: TrackerCategoryHeader.identifier)
        trackerStore.delegate = self

        categories = trackerStore.categories
        completedTrackers = (try? trackerRecordStore.fetchRecords()) ?? []

        reloadVisibleCategories() // вместо reloadData() и reloadPlaceholder() вызываем общий метод фильтрации
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        analyticsService.report(event: .open, screen: .main, item: nil) // экран «Трекеры» появился.
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        analyticsService.report(event: .close, screen: .main, item: nil) // экран «Трекеры» исчез.
    }


    // MARK: - Private Methods
    
    private func reportMainEvent(_ event: String, item: String? = nil) { // добавили необязательное поле item.
        var parameters = ["event": event, "screen": "Main"] // словарь можно дополнить.

        if let item { // кладём item в словарь, только если его передали.
            parameters["item"] = item
        }

        print("AppMetrica: \(parameters)") // выводим в консоль те же поля, которые отправляем.

        AppMetrica.reportEvent(name: "MainScreen", parameters: parameters, onFailure: { error in
            print("Ошибка отправки события AppMetrica: \(error)")
        })
    }



    /// Настраивает внешний вид и элементы навигационной панели.
    private func setupNavigationBar() {
        title = NSLocalizedString("trackers.title", comment: "") // заголовок экрана берём из переводов.
        navigationController?.navigationBar.prefersLargeTitles = true

        let addTrackerButton = UIBarButtonItem(
            image: UIImage(named: "add_tracker"),
            style: .plain,
            target: self,
            action: #selector(didTappedAddButton)
        )
        navigationItem.leftBarButtonItem = addTrackerButton
        
        // ограничиваем ширину пикера, чтобы белая капсула не растягивалась влево
        datePicker.widthAnchor.constraint(equalToConstant: 100).isActive = true
        datePicker.minimumDate = Calendar.current.date(byAdding: .year, value: -10, to: Date()) // самый ранний год — минус 10 лет
        datePicker.maximumDate = Calendar.current.date(byAdding: .year, value: 10, to: Date()) // самый поздний год — плюс 10 лет
        let rightBarButton = UIBarButtonItem(customView: datePicker)
        // убираем внешнюю белую капсулу iOS 26 у кнопок навигации (если доступно в SDK)
        if #available(iOS 26.0, *) {
            addTrackerButton.hidesSharedBackground = true
            rightBarButton.hidesSharedBackground = true
        }
        navigationItem.rightBarButtonItem = rightBarButton


        // поисковая строка под заголовком «Трекеры».
        searchController.searchBar.placeholder = "Поиск"
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchResultsUpdater = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        currentDate = sender.date // сохраняем выбранную дату в свойство currentDate
        reloadVisibleCategories() // пересчитываем список подходящих трекеров и обновляем экран
    }

    /// Обрабатывает нажатие на кнопку добавления нового трекера.
    @objc private func didTappedAddButton() {
        analyticsService.report(event: .click, screen: .main, item: .addTracker) // нажали «+» для создания трекера.
        let createTrackerTypeVC = CreateTrackerTypeViewController() // открываем выбор типа трекера
        createTrackerTypeVC.delegate = self // назначаем себя делегатом
        let navController = UINavigationController(rootViewController: createTrackerTypeVC)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }

    @objc private func didTapFiltersButton() {
        analyticsService.report(event: .click, screen: .main, item: .filter) // нажали кнопку «Фильтры».
        let filtersVC = FiltersViewController(currentFilter: currentFilter) // передаём текущий фильтр, чтобы отметить его галочкой
        filtersVC.delegate = self // назначаем главный экран получателем выбора
        let navController = UINavigationController(rootViewController: filtersVC) // помещаем список в навигацию, чтобы появился заголовок «Фильтры»
        navController.modalPresentationStyle = .pageSheet // показываем модально поверх главного экрана
        present(navController, animated: true) // открываем
    }


    /// Добавляет основные дочерние вьюхи на корневой экран.
    private func setupSubviews() {
        view.addSubview(placeholderContainerView)
        view.addSubview(collectionView)
        view.addSubview(filtersButton)
    }

    /// Устанавливает констрейнты для элементов интерфейса через Auto Layout.
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            placeholderContainerView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            placeholderContainerView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            placeholderContainerView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            placeholderContainerView.heightAnchor.constraint(equalToConstant: 106),

            placeholderImageView.centerXAnchor.constraint(equalTo: placeholderContainerView.centerXAnchor),
            placeholderImageView.topAnchor.constraint(equalTo: placeholderContainerView.topAnchor),
            placeholderImageView.widthAnchor.constraint(equalToConstant: 80),
            placeholderImageView.heightAnchor.constraint(equalToConstant: 80),

            placeholderLabel.topAnchor.constraint(equalTo: placeholderImageView.bottomAnchor, constant: 8),
            placeholderLabel.centerXAnchor.constraint(equalTo: placeholderContainerView.centerXAnchor),

            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            collectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),

            filtersButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            filtersButton.heightAnchor.constraint(equalToConstant: 50),
            filtersButton.widthAnchor.constraint(equalToConstant: 114),
            filtersButton.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor)
        ])
    }

    // Фильтрует categories по выбранному дню недели (currentDate), тексту поиска и выбранному фильтру.
    private func reloadVisibleCategories() {
        let searchText = (searchController.searchBar.text ?? "").lowercased()

        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                // 1. Проверяем день недели (для нерегулярного события после выполнения показываем только в дату выполнения)
                let matchesDay = isTrackerAvailable(tracker) // проверка дня недели вынесена в отдельный метод

                // 2. Проверяем поиск (если строка пустая — подходят все названия)
                let matchesSearch = searchText.isEmpty || tracker.name.lowercased().contains(searchText)

                // 3. Проверяем фильтр (у .all и .today условие всегда истинно — это сброс фильтрации)
                let matchesFilter: Bool // переменная для результата проверки выбранного фильтра
                switch currentFilter { // смотрим на выбранный вариант из TrackerFilter
                case .all, .today:
                    matchesFilter = true // эти варианты не фильтруют трекеры, просто показываем все
                case .completed:
                    matchesFilter = isCompleted(tracker) // оставляем только выполненные на выбранный день
                case .uncompleted:
                    matchesFilter = !isCompleted(tracker) // оставляем только невыполненные
                }

                return matchesDay && matchesSearch && matchesFilter // трекер показывают, когда верны все три условия
            }

            // Если после фильтрации в категории не осталось трекеров — саму категорию (и её заголовок) не показываем
            if trackers.isEmpty {
                return nil
            }

            return TrackerCategory(title: category.title, trackers: trackers)
        }

        collectionView.reloadData()
        reloadPlaceholder()
    }


    /// Показывает нужную заглушку и прячет коллекцию; также управляет видимостью кнопки «Фильтры»
    private func reloadPlaceholder() {
        let hasVisibleTrackers = !visibleCategories.isEmpty // есть ли что показать после фильтрации и поиска

        if hasVisibleTrackers { // если трекеры нашлись — заглушка вообще не нужна
            placeholderContainerView.isHidden = true
            collectionView.isHidden = false
            filtersButton.isHidden = false
            return // дальше не идём
        }

        collectionView.isHidden = true // список скрываем, показываем заглушку
        placeholderContainerView.isHidden = false

        let hasTrackersForDate = categories.contains { category in // проверяем: были ли вообще трекеры на выбранный день до фильтрации
            category.trackers.contains { tracker in
                isTrackerAvailable(tracker) // доступность только по дате, без учёта поиска и фильтра
            }
        }

        placeholderLabel.text = hasTrackersForDate ? "Ничего не найдено" : "Что будем отслеживать?" // меняем текст в зависимости от причины пустого экрана
        filtersButton.isHidden = hasTrackersForDate == false // кнопку оставляем только когда нужно сбрасывать фильтр/поиск
    }


    
    /// Показывает шторку с вопросом про удаление выбранного трекера
    private func showDeleteConfirmation(for tracker: Tracker) {
        let alert = UIAlertController(title: nil, message: "Уверены что хотите удалить трекер?", preferredStyle: .actionSheet) // title nil — заголовка сверху нет, как на макете

        let confirmAction = UIAlertAction(title: "Удалить", style: .destructive) { [weak self] _ in
            self?.deleteTracker(id: tracker.id) // при нажатии "Удалить" вызываем метод удаления, передавая id нужного трекера
        }
        let cancelAction = UIAlertAction(title: "Отменить", style: .cancel) // кнопка отмены просто закрывает шторку

        alert.addAction(confirmAction)
        alert.addAction(cancelAction)
        present(alert, animated: true) // показываем шторку поверх главного экрана
    }
    
    /// Открывает экран редактирования для выбранного трекера: привычки или нерегулярного события
    private func showEditScreen(for tracker: Tracker) {
        let categoryTitle = visibleCategories.first(where: { $0.trackers.contains(where: { $0.id == tracker.id }) })?.title // ищем название категории, в которой лежит этот трекер
        let completedDays = completedTrackers.filter { $0.trackerId == tracker.id }.count // считаем число отметок о выполнении за все дни

        let editViewController: UIViewController // здесь будет нужный экран в зависимости от типа трекера

        if tracker.schedule.isEmpty { // если у трекера нет расписания — это нерегулярное событие
            editViewController = CreateEventViewController(editingTracker: tracker, categoryTitle: categoryTitle) // открываем экран редактирования события
        } else { // иначе это привычка
            editViewController = CreateTrackerViewController(editingTracker: tracker, categoryTitle: categoryTitle, completedDays: completedDays) // открываем экран редактирования привычки
        }

        if let eventVC = editViewController as? CreateEventViewController { // безопасно проверяем, что создали экран события
            eventVC.delegate = self // назначаем главный экран делегатом
        }
        if let habitVC = editViewController as? CreateTrackerViewController { // безопасно проверяем, что создали экран привычки
            habitVC.delegate = self // назначаем главный экран делегатом
        }

        let navController = UINavigationController(rootViewController: editViewController) // помещаем экран в навигацию, чтобы появилась кнопка «Отменить» и заголовок
        navController.modalPresentationStyle = .pageSheet // показываем модально поверх главного экрана
        present(navController, animated: true) // открываем
    }

    
    /// Собирает контекстное меню для карточки переданного трекера
    private func makeContextMenu(for tracker: Tracker) -> UIContextMenuConfiguration {
        return UIContextMenuConfiguration(actionProvider: { [weak self] _ in // слабое захватывание контроллера для всего меню
            let editAction = UIAction(title: "Редактировать") { [weak self] _ in
                self?.analyticsService.report(event: .click, screen: .main, item: .edit) // Нажали «Редактировать» на главном экране.
                self?.showEditScreen(for: tracker) // открываем экран редактирования для этого трекера
            }

            let deleteAction = UIAction(title: "Удалить", attributes: .destructive) { [weak self] _ in
                self?.analyticsService.report(event: .click, screen: .main, item: .delete) // выбрали «Удалить» в меню
                self?.showDeleteConfirmation(for: tracker) // открываем шторку подтверждения именно для этого трекера
            }
            return UIMenu(children: [editAction, deleteAction])
        })
    }


    /// Меняет цвет кнопки «Фильтры»: белым показывает все трекеры, красным — что активен фильтр «Завершённые» или «Незавершённые»
    private func updateFiltersButtonAppearance() {
        let isFilterActive = currentFilter == .completed || currentFilter == .uncompleted // активен ли фильтрующий вариант
        filtersButton.setTitleColor(isFilterActive ? .red1 : .whiteDay, for: .normal) // белый текст — все трекеры, красный — фильтр активен
    }

}

// MARK: - Tracker Operations Extensions

extension TrackersViewController {
    // Сохраняет отметку о выполнении трекера в Core Data и обновляет массив выполненных записей
    private func completeTracker(id: UUID, date: Date) {
        try? trackerRecordStore.addRecord(trackerId: id, date: date)
        completedTrackers = (try? trackerRecordStore.fetchRecords()) ?? []
    }

    // Удаляет отметку о выполнении трекера из Core Data и обновляет массив выполненных записей
    private func uncompleteTracker(id: UUID, date: Date) {
        try? trackerRecordStore.deleteRecord(trackerId: id, date: date)
        completedTrackers = (try? trackerRecordStore.fetchRecords()) ?? []
    }

    // Передаёт новый трекер в TrackerStore для сохранения в базу данных
    private func addTracker(_ tracker: Tracker, toCategoryTitle categoryTitle: String) {
        try? trackerStore.addTracker(tracker: tracker, categoryTitle: categoryTitle)
    }
    
    
    /// Удаляет из базы данных все отметки выполнения и сам трекер по его id
    private func deleteTracker(id: UUID) {
        try? trackerRecordStore.deleteRecords(for: id) // удаляем все записи о выполненных днях этого трекера
        completedTrackers = (try? trackerRecordStore.fetchRecords()) ?? [] // обновляем локальный список всех записей
        try? trackerStore.deleteTracker(with: id) // удаляем сам трекер из базы
    }

    // Проверяет, выполнен ли трекер за выбранную дату (для фильтров «Завершённые» и «Незавершённые»)
    private func isCompleted(_ tracker: Tracker) -> Bool {
        completedTrackers.contains { record in // ищем отметку с этим id и выбранной датой
            record.trackerId == tracker.id && Calendar.current.isDate(record.date, inSameDayAs: currentDate)
        }
    }
    
    // Проверяет, показывать ли трекер на выбранную дату (без учёта поиска и фильтра)
    private func isTrackerAvailable(_ tracker: Tracker) -> Bool {
        guard let filterWeekday = WeekDay.from(date: currentDate) else { return false } // переводим выбранную дату в день недели

        if tracker.schedule.isEmpty { // нерегулярное событие: после выполнения видно только в дату выполнения
            if let completedRecord = completedTrackers.first(where: { $0.trackerId == tracker.id }) {
                return Calendar.current.isDate(completedRecord.date, inSameDayAs: currentDate)
            }
            return true // выполненного события ещё нет — показываем его на любой дате
        }

        return tracker.schedule.contains(filterWeekday) // привычка: показываем только в дни из её расписания
    }

}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    // Количество секций равно числу видимых категорий
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return visibleCategories.count // берём количество из отфильтрованных категорий
    }

    // Количество карточек трекеров в конкретной категории
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return visibleCategories[section].trackers.count // берём трекеры из отфильтрованных категорий
    }

    // Создание и настройка ячейки карточки трекера
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath) as? TrackerCell else {
            return UICollectionViewCell()
        }

        cell.delegate = self

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row] // читаем из visibleCategories
        let trackerId = tracker.id

        let isCompleted = completedTrackers.contains { record in
            let isSameDay = Calendar.current.isDate(record.date, inSameDayAs: currentDate) // используем currentDate
            return record.trackerId == trackerId && isSameDay
        }

        let completedDays = completedTrackers.filter { $0.trackerId == trackerId }.count

        cell.configure(with: tracker, isCompleted: isCompleted, completedDays: completedDays)

        return cell
    }

    // Заголовок каждой категории.
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: TrackerCategoryHeader.identifier, for: indexPath) as? TrackerCategoryHeader else { // безопасное приведение типа через guard let ... as? TrackerCategoryHeader else
            return UICollectionReusableView() // возвращаем пустой UICollectionReusableView, если каст не удался
        }
        header.configure(title: visibleCategories[indexPath.section].title) // передаём только название категории
        return header
    }
}

// MARK: - UICollectionViewDelegate

extension TrackersViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first else { return nil }
        
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row] // достаём объект трекера из отфильтрованного списка по индексу нажатой ячейки
        
        return makeContextMenu(for: tracker) // возвращаем готовую конфигурацию меню; tracker передаётся параметром, а не захватывается
    }
        
    func collectionView(_ collectionView: UICollectionView, contextMenuConfiguration configuration: UIContextMenuConfiguration, highlightPreviewForItemAt indexPath: IndexPath) -> UITargetedPreview? {
        guard let cell = collectionView.cellForItem(at: indexPath) as? TrackerCell else {return nil}
        return UITargetedPreview(view: cell.previewView)
    }
}

// MARK: - TrackerCellDelegate

extension TrackersViewController: TrackerCellDelegate {
    // Обработка нажатия на круглую кнопку выполнения трекера в ячейке
    func completedTracker(cell: TrackerCell) {
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        analyticsService.report(event: .click, screen: .main, item: .track) // нажали кнопку отметки на карточке.

        // Защита от будущих дат (сравниваем только дни, без учета часов и минут)
        let calendar = Calendar.current
        if calendar.compare(currentDate, to: Date(), toGranularity: .day) == .orderedDescending { // сравниваем с currentDate
            return
        }

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row] // берём трекер из visibleCategories

        let isCompleted = completedTrackers.contains { record in
            let isSameDay = calendar.isDate(record.date, inSameDayAs: currentDate) // проверяем по currentDate
            return record.trackerId == tracker.id && isSameDay
        }

        if isCompleted {
            uncompleteTracker(id: tracker.id, date: currentDate) // передаём currentDate
        } else {
            completeTracker(id: tracker.id, date: currentDate) // передаём currentDate
        }

        reloadVisibleCategories() // пересчитываем список по активному фильтру после изменения отметки.
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    // Формула из урока, параметры берём из params.
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let availableWidth = collectionView.bounds.width - params.paddingWidth
        let cellWidth = availableWidth / CGFloat(params.cellCount)

        return CGSize(width: cellWidth, height: 148)
    }

    // Высота заголовка категории.
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 20)
    }

    // Боковые отступы берём из params.
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 12, left: params.leftInset, bottom: 12, right: params.rightInset)
    }

    // Промежуток берём из тех же параметров, что и при расчёте ширины.
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return params.cellSpacing
    }

    // Вертикальный отступ между строками карточек в секции
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}

// MARK: - UISearchResultsUpdating

extension TrackersViewController: UISearchResultsUpdating {
    // Обновление коллекции при изменении текста поиска.
    func updateSearchResults(for searchController: UISearchController) {
        reloadVisibleCategories() // при вводе текста в поиск фильтруем трекеры
    }
}

// MARK: - TrackerCreationDelegate

extension TrackersViewController: TrackerCreationDelegate {
    
    // Получаем созданный трекер через делегат и сохраняем его
    func didCreateTracker(_ tracker: Tracker, categoryTitle: String) {
        addTracker(tracker, toCategoryTitle: categoryTitle)
    }
    
    // Получаем изменённый трекер и обновляем его в базе
    func didUpdateTracker(_ tracker: Tracker, categoryTitle: String) {
        try? trackerStore.updateTracker(tracker, categoryTitle: categoryTitle)
    }

}

// MARK: - TrackerStoreDelegate

extension TrackersViewController: TrackerStoreDelegate {
    // Обновляем список категорий и экран при любых изменениях в базе Core Data
    func storeDidUpdate() {
        categories = trackerStore.categories
        reloadVisibleCategories()
    }
}

// MARK: - FiltersViewControllerDelegate

extension TrackersViewController: FiltersViewControllerDelegate {
    // Получаем выбранный фильтр, запоминаем его и обновляем список трекеров
    func didChooseFilter(_ filter: TrackerFilter) {
        currentFilter = filter // запоминаем выбор — теперь фильтр действует при переключении дней
        updateFiltersButtonAppearance() // обновляем цвет кнопки: белый — все трекеры, красный — фильтр активен

        if filter == .today { // «Трекеры на сегодня» дополнительно переключает календарь на текущий день
            currentDate = Date() // сбрасываем дату на сегодняшнюю (didSet синхронизирует пикер)
        }
        reloadVisibleCategories() // пересчитываем список с учётом нового фильтра
    }
}

