import UIKit

/// Native continuation of LaunchScreen.storyboard: the three stacked posture dots
/// sit exactly where the launch image drew them, then "stack up" and fade away
/// once the web app has loaded. Keep geometry in sync with LaunchMark.imageset
/// (40 × 135 pt, 40 pt dots, 47.5 pt centre-to-centre).
final class SplashView: UIView {
    static let background = UIColor(red: 0xF4 / 255, green: 0xF4 / 255, blue: 0xF5 / 255, alpha: 1)

    private static let dotDiameter: CGFloat = 40
    private static let dotSpacing: CGFloat = 47.5
    private static let colors: [UIColor] = [
        UIColor(red: 0x0D / 255, green: 0x94 / 255, blue: 0x88 / 255, alpha: 1), // --good
        UIColor(red: 0xD9 / 255, green: 0x77 / 255, blue: 0x06 / 255, alpha: 1), // --warn
        UIColor(red: 0xE1 / 255, green: 0x1D / 255, blue: 0x48 / 255, alpha: 1), // --bad
    ]

    private let dots: [UIView]
    private var isDismissing = false

    override init(frame: CGRect) {
        dots = Self.colors.map { color in
            let dot = UIView()
            dot.backgroundColor = color
            dot.layer.cornerRadius = Self.dotDiameter / 2
            dot.layer.cornerCurve = .circular
            return dot
        }
        super.init(frame: frame)
        backgroundColor = Self.background
        isAccessibilityElement = false
        dots.forEach(addSubview)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Launch storyboard centres the mark in the full view (not the safe area).
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        for (index, dot) in dots.enumerated() {
            let offset = CGFloat(index - 1) * Self.dotSpacing
            dot.bounds = CGRect(x: 0, y: 0, width: Self.dotDiameter, height: Self.dotDiameter)
            dot.center = CGPoint(x: center.x, y: center.y + offset)
        }
    }

    /// Plays the hand-off and removes the view. Safe to call more than once.
    func dismiss(completion: (() -> Void)? = nil) {
        guard !isDismissing else { return }
        isDismissing = true

        guard !UIAccessibility.isReduceMotionEnabled else {
            UIView.animate(withDuration: 0.25, animations: { self.alpha = 0 }) { _ in
                self.removeFromSuperview()
                completion?()
            }
            return
        }

        // Each dot pops in turn, top to bottom: "stay stacked".
        for (index, dot) in dots.enumerated() {
            UIView.animateKeyframes(
                withDuration: 0.42,
                delay: Double(index) * 0.08,
                options: [.calculationModeCubic]
            ) {
                UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.45) {
                    dot.transform = CGAffineTransform(scaleX: 1.18, y: 1.18)
                }
                UIView.addKeyframe(withRelativeStartTime: 0.45, relativeDuration: 0.55) {
                    dot.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
                }
            }
        }

        // Then the whole stack lifts slightly and the app shows through.
        UIView.animate(
            withDuration: 0.35,
            delay: 0.5,
            options: [.curveEaseIn],
            animations: {
                self.alpha = 0
                self.dots.forEach { $0.center.y -= 12 }
            },
            completion: { _ in
                self.removeFromSuperview()
                completion?()
            }
        )
    }
}
