import UIKit
import MapLibre

class BusStopAnnotationView: MLNAnnotationView {

  static let reuseIdentifier = "BusStopAnnotationView"

  private let circleSize: CGFloat = 32

  private lazy var circleView: UIView = {
    let view = UIView()
    view.backgroundColor = .systemBlue
    view.layer.cornerRadius = circleSize / 2
    view.layer.borderColor = UIColor.white.cgColor
    view.layer.borderWidth = 2
    view.layer.shadowColor = UIColor.black.cgColor
    view.layer.shadowOffset = CGSize(width: 0, height: 2)
    view.layer.shadowRadius = 4
    view.layer.shadowOpacity = 0.3
    return view
  }()

  private lazy var numberLabel: UILabel = {
    let label = UILabel()
    label.font = .systemFont(ofSize: 16, weight: .bold)
    label.textColor = .white
    label.textAlignment = .center
    return label
  }()

  override init(reuseIdentifier: String?) {
    super.init(reuseIdentifier: reuseIdentifier)
    setupView()
  }

  required init?(coder: NSCoder) {
    super.init(coder: coder)
    setupView()
  }

  private func setupView() {
    frame = CGRect(x: 0, y: 0, width: circleSize, height: circleSize)

    circleView.frame = CGRect(
      x: (bounds.width - circleSize) / 2,
      y: 0,
      width: circleSize,
      height: circleSize
    )
    addSubview(circleView)

    numberLabel.frame = circleView.bounds
    circleView.addSubview(numberLabel)

    isEnabled = true
  }

  func configure(with annotation: BusStopAnnotation, rank: Int) {
    numberLabel.text = "\(rank)"

    circleView.frame = CGRect(
      x: (bounds.width - circleSize) / 2,
      y: 0,
      width: circleSize,
      height: circleSize
    )
    numberLabel.frame = circleView.bounds
  }

  override func setSelected(_ selected: Bool, animated: Bool) {
    super.setSelected(selected, animated: animated)

    if animated {
      UIView.animate(withDuration: 0.2) {
        self.circleView.transform = selected ? CGAffineTransform(scaleX: 1.2, y: 1.2) : .identity
        self.circleView.backgroundColor = selected ? .systemOrange : .systemBlue
      }
    } else {
      circleView.transform = selected ? CGAffineTransform(scaleX: 1.2, y: 1.2) : .identity
      circleView.backgroundColor = selected ? .systemOrange : .systemBlue
    }
  }
}
