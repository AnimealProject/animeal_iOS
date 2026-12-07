//
//  StyleTypography.swift
//  Style
//
//  Created by Диана Тынкован on 9.06.22.
//

import UIKit

/// Describes typography used by the UI components.
///
/// - Note: Instances of this type are used by ``StyleFontsProviders``.
public final class StyleTypography {
    /// Contains appropriate information about fonts family and styles.
    /// `nil` means the system font is used for every style.
    public let preset: StyleFontPreset?

    /// Performs typography initialization.
    ///
    /// - Parameters:
    ///   - preset: A preset that contains appropriate information about fonts family and styles.
    ///   Pass `nil` to use the system font.
    public init(_ preset: StyleFontPreset? = nil) {
        self.preset = preset
    }

    /// Provides an instance of StyleFont in a bold style that contains concreate UIFont or Font you need.
    ///
    /// - Returns: A concrete instance of ``StyleFont``.
    public func bold(_ size: CGFloat) -> StyleFont {
        font(named: preset?.bold, size: size, weight: .bold)
    }

    /// Provides an instance of StyleFont in a medium style that contains concreate UIFont or Font you need.
    ///
    /// - Returns: A concrete instance of ``StyleFont``.
    public func medium(_ size: CGFloat) -> StyleFont {
        font(named: preset?.medium, size: size, weight: .medium)
    }

    /// Provides an instance of StyleFont in a semibold style that contains concreate UIFont or Font you need.
    ///
    /// - Returns: A concrete instance of ``StyleFont``.
    public func semibold(_ size: CGFloat) -> StyleFont {
        font(named: preset?.semibold, size: size, weight: .semibold)
    }

    /// Provides an instance of StyleFont in a regular style that contains concreate UIFont or Font you need.
    ///
    /// - Returns: A concrete instance of ``StyleFont``.
    public func regular(_ size: CGFloat) -> StyleFont {
        font(named: preset?.regular, size: size, weight: .regular)
    }

    /// Provides an instance of StyleFont in a light style that contains concreate UIFont or Font you need.
    ///
    /// - Returns: A concrete instance of ``StyleFont``.
    public func light(_ size: CGFloat) -> StyleFont {
        font(named: preset?.light, size: size, weight: .light)
    }

    private func font(named name: String?, size: CGFloat, weight: UIFont.Weight) -> StyleFont {
        name.flatMap { UIFont(name: $0, size: size) } ?? UIFont.systemFont(ofSize: size, weight: weight)
    }
}
