//
//  CreateTrackerViewController.swift
//  Tracker
//

import UIKit

/// Экран создания регулярной привычки: ввод названия, выбор категории, расписания по дням недели, эмодзи и цвета
final class CreateTrackerViewController: UIViewController, EmojiCollectionViewDelegate, ColorCollectionViewDelegate {
    // MARK: - Properties

    // Делегат для передачи созданного трекера и названия категории на главный экран
    weak var delegate: TrackerCreationDelegate?

    // MARK: - Private Properties
    
    // id редактируемого трекера
    // Редактируемый трекер (nil, если создаётся новая привычка)
    private let editingTracker: Tracker?

    // Исходная категория редактируемого трекера (nil при создании нового)
    private let editingCategoryTitle: String?

    // Количество выполненных дней для отображения в режиме редактирования
    private let completedDays: Int?

    // true, если экран открыт для редактирования существующей привычки, false — если для создания новой
    private var isEditingMode: Bool { editingTracker != nil }


    // название выбранной категории
    private var selectedCategoryTitle: String? = nil {
        didSet {
            updateCategoryButtonTitle()
            updateCreateButtonState()
        }
    }

    // Массив выбранных дней недели для расписания
    private var selectedSchedule: [WeekDay] = [] {
        didSet {
            updateScheduleButtonTitle()
            updateCreateButtonState()
        }
    }

    // Выбранный эмодзи привычки
    private var selectedEmoji: String? {
        didSet {
            updateCreateButtonState()
        }
    }

    // Выбранный цвет привычки
    private var selectedColor: UIColor? {
        didSet {
            updateCreateButtonState()
        }
    }

    // MARK: - UI Components

    // Текстовое поле для ввода названия трекера с отступами внутри
    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.font = .systemFont(ofSize: 17)
        textField.backgroundColor = UIColor(resource: .backgroundDay)
        textField.layer.cornerRadius = 16
        textField.clipsToBounds = true
        textField.clearButtonMode = .whileEditing // крестик очистки текста справа, как в макете
        textField.returnKeyType = .done // кнопка Done на клавиатуре
        textField.delegate = self // делегат для скрытия клавиатуры и лимита 38 символов

        // Создаем отступы слева и справа для текста внутри инпута, чтобы он не прилипал к краям
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: textField.frame.height))
        textField.leftView = paddingView
        textField.leftViewMode = .always

        // отслеживаем ввод текста, чтобы включать/выключать кнопку «Создать»
        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    // Единый светлый контейнер-подложка для опций «Категория» и «Расписание»
    private let optionsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .backgroundDay
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Кнопка выбора категории со стрелочкой справа и современными отступами
    private lazy var categoryButton: UIButton = {
        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .left

        // настраиваем заголовок и серый подзаголовок с категорией по умолчанию через Configuration
        var config = UIButton.Configuration.plain()
        config.title = "Категория"
        config.subtitle = selectedCategoryTitle
        config.titlePadding = 2
        config.baseForegroundColor = .blackDay // Изменено: цвет Black [day] из макета вместо системного .black.
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in // фиксируем шрифт 17 Regular для заголовка.
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 17, weight: .regular)
            return outgoing
        }
        config.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in // задаём подзаголовку шрифт 17 Regular и серый цвет Gray1 из макета.
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 17, weight: .regular)
            outgoing.foregroundColor = .gray1
            return outgoing
        }
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 40)
        button.configuration = config

        let chevron = UIImageView(image: ImageName.chevronRight)
        chevron.tintColor = .gray1
        chevron.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(chevron)

        NSLayoutConstraint.activate([
            chevron.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
            chevron.centerYAnchor.constraint(equalTo: button.centerYAnchor)
        ])

        button.addTarget(self, action: #selector(didTapCategoryButton), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()


    // Тонкая разделительная линия между пунктами «Категория» и «Расписание»
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .lightGray
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Кнопка выбора расписания со стрелочкой справа
    private lazy var scheduleButton: UIButton = {
        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .left

        // используем Configuration, чтобы легко добавлять подпись с выбранными днями недели
        var config = UIButton.Configuration.plain()
        config.title = "Расписание"
        config.titlePadding = 2
        config.baseForegroundColor = .blackDay // Изменено: цвет Black [day] из макета.
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in // фиксируем шрифт 17 Regular для заголовка.
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 17, weight: .regular)
            return outgoing
        }
        config.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in // задаём подзаголовку дней недели шрифт 17 Regular и серый цвет Gray1 из макета.
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 17, weight: .regular)
            outgoing.foregroundColor = .gray1
            return outgoing
        }
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 40)
        button.configuration = config

        let chevron = UIImageView(image: ImageName.chevronRight)
        chevron.tintColor = .gray1
        chevron.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(chevron)

        NSLayoutConstraint.activate([
            chevron.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
            chevron.centerYAnchor.constraint(equalTo: button.centerYAnchor)
        ])

        button.addTarget(self, action: #selector(didTapScheduleButton), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()


    // Горизонтальный стек-контейнер для нижних кнопок управления
    private let buttonsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    // Кнопка «Отменить» с красной рамкой и текстом
    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Отменить", for: .normal)
        button.setTitleColor(.systemRed, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemRed.cgColor
        button.addTarget(self, action: #selector(didTapCancelButton), for: .touchUpInside)
        return button
    }()

    // Кнопка «Создать» (по умолчанию серая, неактивная)
    private lazy var createButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Создать", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .gray
        button.layer.cornerRadius = 16
        button.isEnabled = false // по умолчанию выключена, пока не заполнены поля
        button.addTarget(self, action: #selector(didTapCreateButton), for: .touchUpInside)
        return button
    }()

    // Прокручиваемый контейнер экрана
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    // Внутренний контейнер для всех элементов внутри scrollView
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Блок коллекции выбора эмодзи
    private lazy var emojiCollectionView: EmojiCollectionView = {
        let emojiView = EmojiCollectionView()
        emojiView.delegate = self
        emojiView.translatesAutoresizingMaskIntoConstraints = false
        return emojiView
    }()

    // Блок коллекции выбора цвета
    private lazy var colorCollectionView: ColorCollectionView = {
        let colorView = ColorCollectionView()
        colorView.delegate = self
        colorView.translatesAutoresizingMaskIntoConstraints = false
        return colorView
    }()
    
    // Надпись с количеством выполненных дней (показывается только при редактировании привычки)
    private lazy var daysCounterLabel: UILabel = {
        let label = UILabel() // создаём текстовую метку
        label.font = .systemFont(ofSize: 32, weight: .bold) // крупный жирный шрифт, как на макете
        label.textColor = .blackDay // чёрный цвет текста, как на макете
        label.textAlignment = .center // выравнивание текста по центру
        label.isHidden = true // по умолчанию скрыта: при создании новой привычки её не видно
        label.translatesAutoresizingMaskIntoConstraints = false // включаем Auto Layout вместо автоматической маски
        return label
    }()

    
    // MARK: - Initialization

    /// Инициализатор экрана: без параметров открывает создание, с параметрами — редактирование привычки
    init(editingTracker: Tracker? = nil, categoryTitle: String? = nil, completedDays: Int? = nil) {
        self.editingTracker = editingTracker
        self.editingCategoryTitle = categoryTitle
        self.completedDays = completedDays
        
        super.init(nibName: nil, bundle: nil)
    }

    // Обязательный инициализатор при добавлении своего init (сториборды не используются)
    required init?(coder: NSCoder) {
        nil
    }

    

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        title = "Новая привычка"
        
        if isEditingMode { // если экран открыт для редактирования существующей привычки
            title = "Редактирование привычки" // заменяем заголовок экрана
            createButton.setTitle("Сохранить", for: .normal) // заменяем текст нижней кнопки
        }

        navigationController?.navigationBar.prefersLargeTitles = false

        setupSubviews()
        setupConstraints()
        
        if let tracker = editingTracker { // проверяем: если трекер для редактирования передан (не nil) — распаковываем его в локальную константу tracker
            populateFields(for: tracker) // заполняем поля экрана данными этого трекера
        }
        
        setupHideKeyboardGesture() // скрытие клавиатуры по тапу на экран
    }

    // MARK: - Public Methods

    // Сохраняет выбранный эмодзи
    func didSelectEmoji(_ emoji: String) {
        selectedEmoji = emoji
    }

    // Сохраняет выбранный цвет
    func didSelectColor(_ color: UIColor) {
        selectedColor = color
    }

    // MARK: - Private Methods
    
    /// Заполняет поля экрана существующими данными редактируемого трекера
    private func populateFields(for tracker: Tracker) {
        textField.text = tracker.name
        selectedCategoryTitle = editingCategoryTitle
        selectedSchedule = tracker.schedule
        selectedEmoji = tracker.emoji
        selectedColor = tracker.color
        
        emojiCollectionView.selectEmoji(tracker.emoji)
        colorCollectionView.selectColor(tracker.color)
        
        if let completedDays { // распаковываем опциональное число дней; если nil — выходим из условия
            daysCounterLabel.text = TrackerDaysFormatter.text(for: completedDays) // собираем текст вида «5 дней» используя форматировщик
            daysCounterLabel.isHidden = false // показываем счётчик на экране
        }

    }


    // Добавление подпредставлений
    private func setupSubviews() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(textField)
        contentView.addSubview(daysCounterLabel)
        contentView.addSubview(optionsContainerView)
        optionsContainerView.addSubview(categoryButton)
        optionsContainerView.addSubview(separatorView)
        optionsContainerView.addSubview(scheduleButton)

        contentView.addSubview(emojiCollectionView)
        contentView.addSubview(colorCollectionView)

        contentView.addSubview(buttonsStackView)
        buttonsStackView.addArrangedSubview(cancelButton)
        buttonsStackView.addArrangedSubview(createButton)
    }

    // Настройка программных ограничений
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            textField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: isEditingMode ? 116 : 24),
            textField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textField.heightAnchor.constraint(equalToConstant: 75),
            
            daysCounterLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            daysCounterLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            daysCounterLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            daysCounterLabel.heightAnchor.constraint(equalToConstant: 41), // Добавлено: высота счётчика


            optionsContainerView.topAnchor.constraint(equalTo: textField.bottomAnchor, constant: 24),
            optionsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            optionsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            optionsContainerView.heightAnchor.constraint(equalToConstant: 150),

            categoryButton.topAnchor.constraint(equalTo: optionsContainerView.topAnchor),
            categoryButton.leadingAnchor.constraint(equalTo: optionsContainerView.leadingAnchor),
            categoryButton.trailingAnchor.constraint(equalTo: optionsContainerView.trailingAnchor),
            categoryButton.heightAnchor.constraint(equalToConstant: 75),

            separatorView.topAnchor.constraint(equalTo: categoryButton.bottomAnchor),
            separatorView.leadingAnchor.constraint(equalTo: optionsContainerView.leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: optionsContainerView.trailingAnchor, constant: -16),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5),

            scheduleButton.topAnchor.constraint(equalTo: separatorView.bottomAnchor),
            scheduleButton.leadingAnchor.constraint(equalTo: optionsContainerView.leadingAnchor),
            scheduleButton.trailingAnchor.constraint(equalTo: optionsContainerView.trailingAnchor),
            scheduleButton.heightAnchor.constraint(equalToConstant: 75),

            emojiCollectionView.topAnchor.constraint(equalTo: optionsContainerView.bottomAnchor, constant: 32),
            emojiCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            emojiCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            emojiCollectionView.heightAnchor.constraint(equalToConstant: 224),

            colorCollectionView.topAnchor.constraint(equalTo: emojiCollectionView.bottomAnchor, constant: 16),
            colorCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            colorCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            colorCollectionView.heightAnchor.constraint(equalToConstant: 224),

            buttonsStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            buttonsStackView.topAnchor.constraint(equalTo: colorCollectionView.bottomAnchor, constant: 16),
            buttonsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            buttonsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            buttonsStackView.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    /// Склоняет слово «день» в зависимости от числа (1 день, 2 дня, 5 дней)
    private func formatDaysText(_ count: Int) -> String {
        let remainder100 = count % 100 // остаток от деления на 100 — нужен для чисел 11–14
        let remainder10 = count % 10 // остаток от деления на 10 — последняя цифра числа
        if remainder100 >= 11 && remainder100 <= 14 { // для 11–14 всегда «дней» (11 дней, 14 дней)
            return "\(count) дней"
        }
        switch remainder10 { // смотрим на последнюю цифру
        case 1: return "\(count) день" // 1, 21, 31 день
        case 2, 3, 4: return "\(count) дня" // 2, 3, 4, 22 дня
        default: return "\(count) дней" // всё остальное: 5, 10, 20 дней
        }
    }


    // Проверяем, введено ли название и выбраны ли расписание, эмодзи и цвет
    private func updateCreateButtonState() {
        let name = (textField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let isValid = !name.isEmpty && !selectedSchedule.isEmpty && selectedEmoji != nil && selectedColor != nil && selectedCategoryTitle != nil
        createButton.isEnabled = isValid
        createButton.backgroundColor = isValid ? (UIColor(named: "Black [day]") ?? .black) : .gray
    }

    // Обновляем подпись под кнопкой «Расписание» (например, «Пн, Ср, Пт» или «Каждый день»)
    private func updateScheduleButtonTitle() {
        var config = scheduleButton.configuration
        if selectedSchedule.count == WeekDay.allCases.count {
            config?.subtitle = "Каждый день"
        } else if selectedSchedule.isEmpty {
            config?.subtitle = nil
        } else {
            let shortNames: [WeekDay: String] = [.monday: "Пн", .tuesday: "Вт", .wednesday: "Ср", .thursday: "Чт", .friday: "Пт", .saturday: "Сб", .sunday: "Вс"]
            config?.subtitle = selectedSchedule.compactMap { shortNames[$0] }.joined(separator: ", ")
        }
        scheduleButton.configuration = config
    }

    // Жест для скрытия клавиатуры при нажатии на свободное место
    private func setupHideKeyboardGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    @objc private func hideKeyboard() {
        view.endEditing(true)
    }

    @objc private func textFieldDidChange() {
        updateCreateButtonState()
    }

    @objc private func didTapCategoryButton() {
        let categoryVC = CategorySelectionViewController(selectedCategoryTitle: selectedCategoryTitle)
        categoryVC.onCategorySelected = { [weak self] title in
            self?.selectedCategoryTitle = title
        }
        let navController = UINavigationController(rootViewController: categoryVC)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }

    @objc private func didTapScheduleButton() {
        // передаём уже выбранные дни и подписываемся на возврат результата
        let scheduleVC = ScheduleViewController(selectedDays: selectedSchedule)
        scheduleVC.onScheduleSelected = { [weak self] days in
            self?.selectedSchedule = days
        }
        let navController = UINavigationController(rootViewController: scheduleVC)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }

    @objc private func didTapCancelButton() {
        view.window?.rootViewController?.dismiss(animated: true) // закрываем оба модальных окна
    }

    @objc private func didTapCreateButton() {
        guard let name = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return }
        guard let selectedEmoji, let selectedColor, let selectedCategoryTitle else { return }
        
        if isEditingMode, let editingTracker { // если экран открыт для редактирования и трекер доступен
            let updatedTracker = Tracker(id: editingTracker.id, name: name, color: selectedColor, emoji: selectedEmoji, schedule: selectedSchedule) // создаём трекер с прежним id
            delegate?.didUpdateTracker(updatedTracker, categoryTitle: selectedCategoryTitle) // передаём изменённый трекер делегату
            view.window?.rootViewController?.dismiss(animated: true) // закрываем экран
            return // выходим, чтобы не создался новый трекер
        }


        let newTracker = Tracker(
            id: UUID(),
            name: name,
            color: selectedColor,
            emoji: selectedEmoji,
            schedule: selectedSchedule
        )

        delegate?.didCreateTracker(newTracker, categoryTitle: selectedCategoryTitle) // передаём трекер через делегат
        view.window?.rootViewController?.dismiss(animated: true) // закрываем оба модальных окна
    }
    
    private func updateCategoryButtonTitle() {
        var config = categoryButton.configuration
        config?.subtitle = selectedCategoryTitle
        categoryButton.configuration = config

    }
}

// MARK: - UITextFieldDelegate

extension CreateTrackerViewController: UITextFieldDelegate {
    // Закрытие клавиатуры по кнопке Done
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    // Ограничение длины вводимого названия до 38 символов
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        return updatedText.count <= 38
    }
}
