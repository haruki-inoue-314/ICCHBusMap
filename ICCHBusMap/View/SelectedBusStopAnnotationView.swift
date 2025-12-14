import UIKit
import MapLibre

class SelectedBusStopAnnotationView: MLNAnnotationView {
  
  static let reuseIdentifier = "SelectedBusStopAnnotationView"
  
  private let circleSize: CGFloat = 40
  
  private lazy var circleView: UIView = {
    let view = UIView()
    view.backgroundColor = .systemOrange
    view.layer.cornerRadius = circleSize / 2
    view.layer.borderColor = UIColor.white.cgColor
    view.layer.borderWidth = 3
    view.layer.shadowColor = UIColor.black.cgColor
    view.layer.shadowOffset = CGSize(width: 0, height: 2)
    view.layer.shadowRadius = 4
    view.layer.shadowOpacity = 0.3
    return view
  }()
  
  private lazy var busIconView: UIImageView = {
    let imageView = UIImageView()
    let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
    imageView.image = UIImage(systemName: "bus.fill", withConfiguration: config)
    imageView.tintColor = .white
    imageView.contentMode = .scaleAspectFit
    return imageView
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
    
    let iconSize: CGFloat = 22
    busIconView.frame = CGRect(
      x: (circleSize - iconSize) / 2,
      y: (circleSize - iconSize) / 2,
      width: iconSize,
      height: iconSize
    )
    circleView.addSubview(busIconView)
    
    isEnabled = true
  }
  
  func configure(with annotation: BusStopAnnotation) {
    circleView.frame = CGRect(
      x: (bounds.width - circleSize) / 2,
      y: 0,
      width: circleSize,
      height: circleSize
    )
  }
}
