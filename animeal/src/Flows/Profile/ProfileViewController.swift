// System
import UIKit

// SDK
import UIComponents
import Style
import Common

final class ProfileViewController: BaseViewController, ProfileViewable, ScreenAccessible {
    static var screenIdentifier: String { ProfileViewModel.AccessibilityID.screen }
    // MARK: - Private properties
    private lazy var subtitleView: UILabel = {
        let item = UILabel().prepareForAutoLayout()
        item.textColor = designEngine.colors.textPrimary
        item.font = designEngine.fonts.primary.semibold(16.0)
        item.numberOfLines = 0
        return item
    }()
    private let scrollView = UIScrollView().prepareForAutoLayout()
    private let contentView = UIStackView().prepareForAutoLayout()
    private let inputsContentView = UIStackView().prepareForAutoLayout()
    private let buttonsView = ButtonContainerView(axis: .horizontal).prepareForAutoLayout()

    // MARK: - Dependencies
    private let viewModel: ProfileViewModelProtocol

    // MARK: - Initialization
    init(viewModel: ProfileViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        applyScreenIdentifier()
        setup()
        bind()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.prefersLargeTitles = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.prefersLargeTitles = false
    }

    // MARK: - State
    func applyHeader(_ viewHeader: ProfileViewHeader) {
        navigationItem.title = viewHeader.title
        subtitleView.text = viewHeader.subtitle
    }

    func applyItemsSnapshot(_ viewItemsSnapshot: ProfileViewItemsSnapshot) {
        if viewItemsSnapshot.resetPreviousItems {
            createViewItems(viewItemsSnapshot.viewItems)
        } else {
            updateViewItems(viewItemsSnapshot.viewItems)
        }
    }

    func applyActions(_ viewActions: [ProfileViewAction]) {
        buttonsView.configure(viewActions.map { $0.buttonView })
        shouldShowCancelButton(viewModel.didStartEditing)
    }

    func applyConfiguration(_ viewConfiguration: ProfileViewConfiguration) {
        navigationItem.hidesBackButton = viewConfiguration.hidesBackButton
        if !viewConfiguration.hidesBackButton {
            navigationItem.hidesBackButton = true
            let image = UIImage(named: Asset.Images.arrowBackOffset.name)
            let backButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(backTapped))
            backButton.accessibilityIdentifier = CommonAccessibilityID.backButton
            navigationItem.leftBarButtonItem = backButton
        }
    }

    @objc private func backTapped() {
        viewModel.handleBackButton()
    }
    @objc private func cancelTapped() {
        viewModel.handleCancelButton()
    }

    func shouldShowCancelButton(_ shouldShow: Bool) {
        let cancelButton = UIBarButtonItem(
            title: "Cancel",
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )
        cancelButton.accessibilityIdentifier = ProfileViewModel.AccessibilityID.cancelButton
        navigationItem.rightBarButtonItem = shouldShow ? cancelButton : nil
    }
}

private extension ProfileViewController {
    // MARK: - Setup
    func setup() {
        view.backgroundColor = designEngine.colors.backgroundPrimary
        setupKeyboardHandling()

        view.addSubview(scrollView)
        scrollView.leadingAnchor ~= view.leadingAnchor + 26.0
        scrollView.topAnchor ~= view.topAnchor
        scrollView.trailingAnchor ~= view.trailingAnchor - 26.0
        scrollView.canCancelContentTouches = false
        scrollView.showsVerticalScrollIndicator = false

        scrollView.addSubview(contentView)
        contentView.leadingAnchor ~= scrollView.contentLayoutGuide.leadingAnchor
        contentView.topAnchor ~= scrollView.contentLayoutGuide.topAnchor
        contentView.trailingAnchor ~= scrollView.contentLayoutGuide.trailingAnchor
        contentView.bottomAnchor ~= scrollView.contentLayoutGuide.bottomAnchor

        contentView.widthAnchor ~= scrollView.frameLayoutGuide.widthAnchor
        let contentHeightConstraint = contentView.heightAnchor.constraint(
            equalTo: scrollView.frameLayoutGuide.heightAnchor
        )
        contentHeightConstraint.priority = UILayoutPriority.defaultHigh
        contentHeightConstraint.isActive = true
        contentView.axis = .vertical
        contentView.spacing = 32.0

        inputsContentView.axis = .vertical
        inputsContentView.spacing = 32.0

        contentView.addArrangedSubview(subtitleView)
        contentView.addArrangedSubview(inputsContentView)

        view.addSubview(buttonsView)
        buttonsView.leadingAnchor ~= view.leadingAnchor
        buttonsView.trailingAnchor ~= view.trailingAnchor
        buttonsView.bottomAnchor ~= view.keyboardLayoutGuide.topAnchor
        scrollView.bottomAnchor ~= buttonsView.topAnchor
        buttonsView.backgroundColor = designEngine.colors.backgroundPrimary

        buttonsView.onTap = { [weak self] identifier in
            self?.viewModel.handleActionEvent(
                ProfileViewActionEvent.tapInside(identifier)
            )
        }
    }

    // MARK: - Binding
    func bind() {
        viewModel.onHeaderHasBeenPrepared = { [weak self] viewHeader in
            self?.applyHeader(viewHeader)
        }
        viewModel.onItemsHaveBeenPrepared = { [weak self] viewSnapshot in
            self?.applyItemsSnapshot(viewSnapshot)
        }
        viewModel.onActionsHaveBeenPrepared = { [weak self] viewActions in
            self?.applyActions(viewActions)
        }
        viewModel.onConfigurationHasBeenPrepared = { [weak self] viewConfiguration in
            self?.applyConfiguration(viewConfiguration)
        }
        viewModel.load()
    }

    // MARK: - Configuration
    func createViewItems(_ viewItems: [ProfileViewItemProtocol]) {
        inputsContentView.arrangedSubviews.forEach {
            $0.removeFromSuperview()
        }
        viewItems.forEach { item in
            switch item.type {
            case .phone:
                guard let model = (item as? ProfileTextFieldViewItem)?.phoneModel else { return }
                let inputView = PhoneInputView()
                inputView.configure(model)
                inputView.applyAccessibilityIdentifiers(
                    field: ProfileViewModel.AccessibilityID.phoneField,
                    countryCode: ProfileViewModel.AccessibilityID.countryCode
                )
                #if DEBUG || QA_MENU
                inputView.codeWasTapped = { [weak self] _ in
                    self?.viewModel.handleActionEvent(
                        ProfileViewActionEvent.itemWasTapped(item.identifier)
                    )
                }
                #endif
                inputView.didBeginEditing = { [weak self] textInput in
                    guard let self = self else { return }
                    let text = textInput.text
                    let result = self.viewModel.handleItemEvent(
                        .changeText(.beginEditing(item.identifier, text))
                    )
                    textInput.setCursorLocation(result.caretOffset)
                }
                inputView.shouldChangeCharacters = { [weak self] textInput, range, string in
                    guard let self = self else { return true }
                    let text = textInput.text
                    let result = self.viewModel.handleItemEvent(
                        .changeText(
                            .shouldChangeCharactersIn(item.identifier, text, range, string)
                        )
                    )
                    textInput.text = result.formattedText
                    textInput.setCursorLocation(result.caretOffset)

                    self.viewModel.handleItemEvent(
                        .changeText(.didChange(item.identifier, result.formattedText))
                    )

                    return false
                }
                inputView.didEndEditing = { [weak self] textInput in
                    self?.viewModel.handleItemEvent(
                        .changeText(.endEditing(item.identifier, textInput.text))
                    )
                }
                inputsContentView.addArrangedSubview(inputView)
            case .birthday:
                guard let model: AgeConsentView.AgeConsentViewModel
                        = (item as? ProfileAgeConsentViewItem)?.ageConsentModel else {

                    return
                }

                let ageConsentView = AgeConsentView()
                ageConsentView.onTap = { [weak self] selected in
                    self?.viewModel.handleItemEvent(.clickCheckBox(item.identifier, selected))
                }
                ageConsentView.configure(model)
                inputsContentView.addArrangedSubview(ageConsentView)
            default:
                guard let model = (item as? ProfileTextFieldViewItem)?.model else { return }
                let inputView = DefaultInputView()
                inputView.configure(model)
                inputView.applyFieldAccessibilityIdentifier(item.type.accessibilityIdentifier)
                inputsContentView.addArrangedSubview(inputView)
                inputView.shouldChangeCharacters = { [weak self] textInput, range, string in
                    let text = textInput.text
                        .map {
                            let start = $0.index($0.startIndex, offsetBy: 0)
                            let end = $0.index($0.startIndex, offsetBy: range.location)
                            let index = start..<end
                            return String($0[index]) + string
                        }
                    self?.viewModel.handleItemEvent(
                        .changeText(.didChange(item.identifier, text))
                    )

                    return true
                }
                inputView.didEndEditing = { [weak self] textInput in
                    self?.viewModel.handleItemEvent(
                        .changeText(.endEditing(item.identifier, textInput.text))
                    )
                }
            }
        }
    }

    func updateViewItems(_ viewItems: [ProfileViewItemProtocol]) {
        let identifiedViewInputs = inputsContentView.arrangedSubviews
            .compactMap { $0 as? TextInputDecoratable }
            .reduce([String: TextInputDecoratable]()) { partialResult, input in
                var result = partialResult
                result[input.identifier] = input
                return result
            }

        let ageConsentView = inputsContentView.arrangedSubviews
            .compactMap { $0 as? AgeConsentView }.first

        viewItems.forEach { viewItem in
            switch viewItem.type {
            case .phone:
                guard let inputView = identifiedViewInputs[viewItem.identifier] as? PhoneInputView,
                      let item = viewItem as? ProfileTextFieldViewItem else {

                    return
                }

                inputView.configure(item.phoneModel)

            case .birthday:
                guard let inputView = ageConsentView,
                      let model = (viewItem as? ProfileAgeConsentViewItem)?.ageConsentModel else { return }
                inputView.configure(model)

            default:
                guard let inputView = identifiedViewInputs[viewItem.identifier] as? DefaultInputView,
                      let item = viewItem as? ProfileTextFieldViewItem else { return }

                    inputView.configure(item.model)
            }
        }
    }
}

private extension ProfileItemType {
    var accessibilityIdentifier: String {
        switch self {
        case .name:
            return ProfileViewModel.AccessibilityID.nameField
        case .surname:
            return ProfileViewModel.AccessibilityID.surnameField
        case .email:
            return ProfileViewModel.AccessibilityID.emailField
        case .phone:
            return ProfileViewModel.AccessibilityID.phoneField
        case .birthday:
            return ProfileViewModel.AccessibilityID.ageConsent
        }
    }
}
