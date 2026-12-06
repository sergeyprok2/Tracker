//
//  CategoryCell.swift
//  Tracker
//
//

import UIKit

final class CategoryCell: UITableViewCell {
    
    static let identifier = "CategoryCell"
    
    // Добавлено: линия под строкой категории.
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    
    // Текстовая метка с названием дня недели
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        setupCellSubviews()
        setupCellConstraints()
    }

    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Public Methods

    // Метод внешнего наполнения ячейки данными
    func configure(with title: String, isSelected: Bool, showsSeparator: Bool) { // добавлен параметр showsSeparator.
        titleLabel.text = title
        accessoryType = isSelected ? .checkmark : .none
        tintColor = .systemBlue
        separatorView.isHidden = showsSeparator == false // Добавлено: обновляем видимость при каждом использовании ячейки.
    }


    // MARK: - Private Methods

    // Добавление метки и переключателя в ячейку
    private func setupCellSubviews() {
        contentView.addSubview(titleLabel)
        addSubview(separatorView)
    }

    // Настройка расположения элементов внутри ячейки
    private func setupCellConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            separatorView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            separatorView.bottomAnchor.constraint(equalTo: bottomAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }
}
