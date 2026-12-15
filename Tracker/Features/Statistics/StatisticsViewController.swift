//
//  StatisticsViewController.swift
//  Tracker
//

import UIKit

/// Экран вкладки «Статистика» (заготовка для будущих спринтов)
final class StatisticsViewController: UIViewController {
    
    // хранилище отметок для подсчёта статистики.
    private let trackerRecordStore = TrackerRecordStore()

    // одна карточка, которую обновляем при каждом открытии вкладки.
    private let cardView = CompletedTrackersCardView(completedCount: 0)
    
    // общий контейнер, чтобы показывать и скрывать всю заглушку.
    private let emptyStateView = UIStackView()


    
    // Настраивает экран при первой загрузке.
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .whiteDay
        title = NSLocalizedString("statistics.title", comment: "") // заголовок статистики берём из переводов.
        navigationController?.navigationBar.prefersLargeTitles = true

        setupCompletedCard() // здесь только добавляем карточку на экран.
        setupEmptyState()
    }

    // перечитывает отметки перед каждым появлением вкладки.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        do {
            let records = try trackerRecordStore.fetchRecords()
            cardView.updateCompletedCount(records.count)
            cardView.isHidden = records.isEmpty // при нуле отметок скрываем карточку.
            emptyStateView.isHidden = records.isEmpty == false // при наличии отметок скрываем заглушку.
        } catch {
            cardView.isHidden = true
            print("Ошибка загрузки статистики: \(error)")
        }
    }



    // Размещает картинку и подпись пустой статистики.
    private func setupEmptyState() {
        let imageView = UIImageView(image: UIImage(named: "Statistics_empty"))
        imageView.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = "Анализировать пока нечего"
        label.font = .systemFont(ofSize: 12, weight: .medium) //системный шрифт размером 12 пунктов, medium — средняя насыщенность.
        label.textColor = .blackDay
        label.textAlignment = .center //выравниваем текст по центру метки

        emptyStateView.addArrangedSubview(imageView) // картинка идёт первой в раскладке.
        emptyStateView.addArrangedSubview(label) // подпись идёт под картинкой.
        emptyStateView.axis = .vertical // элементы идут сверху вниз: сначала картинка, затем подпись
        emptyStateView.alignment = .center // центрируем оба элемента по горизонтали внутри контейнера
        emptyStateView.spacing = 8 // оставляем между картинкой и подписью 8 пунктов
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateView) // добавляем контейнер на экран

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),
            label.heightAnchor.constraint(equalToConstant: 18),
            emptyStateView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            emptyStateView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            emptyStateView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
    }
    
    // Добавляет карточку завершённых трекеров и задаёт её положение на экране.
    private func setupCompletedCard() {
        view.addSubview(cardView)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            cardView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            cardView.heightAnchor.constraint(equalToConstant: 90)
        ])
    }



}
