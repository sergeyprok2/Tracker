import UIKit

// Карточка с общим числом отметок о выполнении.
final class CompletedTrackersCardView: UIStackView {
    
    // слой с цветами градиентной обводки.
    private let borderGradient: CAGradientLayer = {
        let gradient = CAGradientLayer()
        let colorConverter = UIColorMarshalling()
        gradient.colors = ["FD4C49", "46E69D", "007BFA"].map { colorConverter.color(from: $0).cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        return gradient
    }()

    // маска, которая показывает градиент только по контуру.
    private let borderMask: CAShapeLayer = {
        let mask = CAShapeLayer()
        mask.fillColor = UIColor.clear.cgColor
        mask.strokeColor = UIColor.black.cgColor
        mask.lineWidth = 1
        return mask
    }()
    
    // метка счётчика, которую можно обновлять после создания карточки.
    private let countLabel = UILabel()


    // Создаёт карточку с переданным количеством отметок.
    init(completedCount: Int) {
        super.init(frame: .zero)
        
        countLabel.text = String(completedCount) // значение количества отметок
        countLabel.font = .systemFont(ofSize: 34, weight: .bold) // задаём крупный жирный системный шрифт: 34 пункта, .bold — «жирный»
        countLabel.textColor = .blackDay

        let captionLabel = UILabel() // создаём вторую метку. captionLabel — «метка подписи»
        captionLabel.text = "Трекеров завершено"
        captionLabel.font = .systemFont(ofSize: 12, weight: .medium) // системный шрифт 12 пунктов, .medium — «средняя насыщенность»
        captionLabel.textColor = .blackDay

        axis = .vertical //  ставим элементы друг под другом
        alignment = .leading // выравниваем обе метки по левому краю
        spacing = 7 // промежуток между метками
        isLayoutMarginsRelativeArrangement = true // говорим стеку размещать элементы с учётом внутренних отступов
        layoutMargins = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12) // задаём эти отступы: по 12 пунктов с каждой стороны. UIEdgeInsets — тип UIKit для четырёх отступов. Это расстояние от края карточки до её содержимого, а не от края экрана
        translatesAutoresizingMaskIntoConstraints = false

        addArrangedSubview(countLabel)
        addArrangedSubview(captionLabel)
        
        borderGradient.mask = borderMask // показываем градиент только через маску.
        layer.insertSublayer(borderGradient, at: 0) // помещаем градиент под метками.
        
    }
    
    // меняет число на уже созданной карточке.
    func updateCompletedCount(_ completedCount: Int) {
        countLabel.text = String(completedCount)
    }


    // Карточка создаётся кодом, а не загружается из сториборда.
    required init(coder: NSCoder) {
        fatalError("Карточку нужно создавать через init(completedCount:)")
    }
    
    // подгоняет рамку под текущий размер карточки.
    override func layoutSubviews() {
        super.layoutSubviews()

        borderGradient.frame = bounds
        borderMask.frame = borderGradient.bounds

        let borderRect = borderMask.bounds.insetBy(dx: 0.5, dy: 0.5)
        borderMask.path = UIBezierPath(roundedRect: borderRect, cornerRadius: 15.5).cgPath
    }

}
