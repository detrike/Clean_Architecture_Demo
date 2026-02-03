import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, LiquidTabBarDelegate {
    
    private var methodChannel: FlutterMethodChannel?
    private var liquidTabBar: LiquidTabBar?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        // 1. Setup Flutter Controller
        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
        
        // 2. Setup Method Channel
        methodChannel = FlutterMethodChannel(name: "com.example.demo/navigation",
                                             binaryMessenger: controller.binaryMessenger)
        
        methodChannel?.setMethodCallHandler({ [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }
            switch call.method {
            case "showNavBar":
                self.showNavBar()
                result(nil)
            case "hideNavBar":
                self.hideNavBar()
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        })
        
        // 3. Register Plugins
        GeneratedPluginRegistrant.register(with: self)
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    // MARK: - Navigation Logic
    
    private func showNavBar() {
        guard let controller = window?.rootViewController else { return }
        
        if liquidTabBar == nil {
            let width: CGFloat = controller.view.bounds.width - 40
            let height: CGFloat = 70
            let bottomPadding: CGFloat = controller.view.safeAreaInsets.bottom
            let y = controller.view.bounds.height - height - (bottomPadding > 0 ? bottomPadding : 20)
            
            let frame = CGRect(x: 20, y: y, width: width, height: height)
            liquidTabBar = LiquidTabBar(frame: frame)
            liquidTabBar?.delegate = self
            controller.view.addSubview(liquidTabBar!)
            
            // Initial animation?
            liquidTabBar?.alpha = 0
            UIView.animate(withDuration: 0.5) {
                self.liquidTabBar?.alpha = 1
            }
        }
    }
    
    private func hideNavBar() {
        guard let bar = liquidTabBar else { return }
        UIView.animate(withDuration: 0.3, animations: {
            bar.alpha = 0
        }) { _ in
            bar.removeFromSuperview()
            self.liquidTabBar = nil
        }
    }
    
    // MARK: - LiquidTabBarDelegate
    
    func didSelectTab(at index: Int) {
        methodChannel?.invokeMethod("tabSelected", arguments: index)
    }
}

// MARK: - LiquidTabBar Component

protocol LiquidTabBarDelegate: AnyObject {
    func didSelectTab(at index: Int)
}

class LiquidTabBar: UIView {
    
    weak var delegate: LiquidTabBarDelegate?
    private var buttons: [UIButton] = []
    private var visualEffectView: UIVisualEffectView!
    private var selectedIndex: Int = 0
    private var selectionBubble: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        self.backgroundColor = .clear
        
        // 1. Create the blurred glass background
        // Using .systemUltraThinMaterial for maximum transparency ("liquid" feel)
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        visualEffectView = UIVisualEffectView(effect: blurEffect)
        visualEffectView.frame = self.bounds
        visualEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        visualEffectView.layer.cornerRadius = 30
        visualEffectView.layer.masksToBounds = true
        // Reduce alpha slightly to increase see-through effect
        visualEffectView.alpha = 0.95
        // Add a subtle border to define edges against white backgrounds
        visualEffectView.layer.borderWidth = 0.5
        visualEffectView.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        
        self.addSubview(visualEffectView)
        
        // 2. Add Shadow
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 0, height: 8)
        self.layer.shadowOpacity = 0.25
        self.layer.shadowRadius = 15
        
        // 3. Selection Bubble (Liquid Indicator)
        selectionBubble = UIView()
        selectionBubble.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
        selectionBubble.layer.cornerRadius = 20
        selectionBubble.isUserInteractionEnabled = false
        self.addSubview(selectionBubble)

        // 4. Add Buttons
        let iconNames = ["house.fill", "magnifyingglass", "person.fill"]
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        for (index, name) in iconNames.enumerated() {
            let button = UIButton()
            let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
            let image = UIImage(systemName: name, withConfiguration: config)
            button.setImage(image, for: .normal)
            // Adaptive colors
            button.tintColor = index == 0 ? .systemBlue : .secondaryLabel
            button.tag = index
            button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
            buttons.append(button)
            stackView.addArrangedSubview(button)
        }
        
        self.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: self.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        ])
        
        // Initial bubble position
        layoutIfNeeded()
        updateBubblePosition(index: 0, animated: false)
    }
    
    @objc private func buttonTapped(_ sender: UIButton) {
        let index = sender.tag
        selectTab(at: index)
    }
    
    func selectTab(at index: Int) {
        if index == selectedIndex { return }
        selectedIndex = index
        
        // Animate
        let feedback = UIImpactFeedbackGenerator(style: .light)
        feedback.impactOccurred()
        
        updateBubblePosition(index: index, animated: true)
        
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseInOut) {
            self.buttons.forEach { $0.tintColor = .secondaryLabel }
            self.buttons[index].tintColor = .systemBlue
            
            self.buttons.forEach { $0.transform = .identity }
            self.buttons[index].transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }
        
        delegate?.didSelectTab(at: index)
    }
    
    private func updateBubblePosition(index: Int, animated: Bool) {
        guard !buttons.isEmpty else { return }
        let button = buttons[index]
        // Estimate frame relative to self
        let buttonFrame = button.convert(button.bounds, to: self)
        // Bubble size roughly matches button hit area or icon
        let bubbleSize = CGSize(width: 50, height: 50)
        let bubbleFrame = CGRect(
            x: buttonFrame.midX - bubbleSize.width/2,
            y: buttonFrame.midY - bubbleSize.height/2,
            width: bubbleSize.width,
            height: bubbleSize.height
        )
        
        if animated {
            UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: []) {
                self.selectionBubble.frame = bubbleFrame
            }
        } else {
            self.selectionBubble.frame = bubbleFrame
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        visualEffectView.frame = self.bounds
        if selectionBubble.frame == .zero {
            updateBubblePosition(index: selectedIndex, animated: false)
        }
    }
}
