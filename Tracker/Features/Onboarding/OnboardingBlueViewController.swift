//
//  OnboardingBlueViewController.swift
//  Tracker
//
//

import UIKit

final class OnboardingBlueViewController: UIViewController {
    
    var onFinishTapped: (() -> Void)?
    
    private lazy var imageBlue: UIImageView = {
        let image = UIImageView()
        image.image = UIImage(named: "Image_blue")
        image.translatesAutoresizingMaskIntoConstraints = false
        return image
    }()
    
    private lazy var finishOnboardingButton: UIButton = {
        let button = UIButton()
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitle("Вот это технологии!", for: .normal)
        button.setTitleColor(.whiteDay, for: .normal)
        button.backgroundColor = .blackDay
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(didTapButton), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private lazy var label: UILabel = {
        let label = UILabel()
        label.text = "Отслеживайте только то, что хотите"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.numberOfLines = 2
        label.textAlignment = .center
        label.textColor = .blackDay
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupSubviews()
        setupConstraints()
        
    }
    
    @objc private func didTapButton() {
        onFinishTapped?()
    }
    
    private func setupSubviews() {
        view.addSubview(imageBlue)
        view.addSubview(finishOnboardingButton)
        view.addSubview(label)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            imageBlue.topAnchor.constraint(equalTo: view.topAnchor),
            imageBlue.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            imageBlue.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageBlue.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            finishOnboardingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            finishOnboardingButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            finishOnboardingButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            finishOnboardingButton.heightAnchor.constraint(equalToConstant: 60),
            
            label.bottomAnchor.constraint(equalTo: finishOnboardingButton.topAnchor, constant: -160),
            label.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
//            label.heightAnchor.constraint(equalToConstant: 76)
            
        ])
    }
}
