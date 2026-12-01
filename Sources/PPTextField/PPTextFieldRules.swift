/// 可单独使用的输入规则，不依赖 UIKit。
public struct PPTextFieldRules: Equatable, Sendable {
    public enum Mode: Equatable, Sendable {
        case text
        case digits
        case phone
        case decimal(fractionDigits: Int = 2, allowsLeadingSeparator: Bool = false, separator: Character = ".")
        case password
    }

    public enum LengthCounting: Equatable, Sendable {
        /// 用户看到的一个字符计一位，包括组合重音和组合 emoji。
        case characters
        /// 一个含非 ASCII 字符的字素计两位。无关输入法语言。
        case nonASCIIAsTwo
    }

    public var mode: Mode
    public var maximumLength: Int?
    public var lengthCounting: LengthCounting
    public var allowsSpecialCharacters: Bool
    public var additionalAllowedCharacters: Set<Character>
    public var disallowedCharacters: Set<Character>

    public init(
        mode: Mode = .text,
        maximumLength: Int? = nil,
        lengthCounting: LengthCounting = .characters,
        allowsSpecialCharacters: Bool = true,
        additionalAllowedCharacters: Set<Character> = [],
        disallowedCharacters: Set<Character> = []
    ) {
        self.mode = mode
        self.maximumLength = maximumLength
        self.lengthCounting = lengthCounting
        self.allowsSpecialCharacters = allowsSpecialCharacters
        self.additionalAllowedCharacters = additionalAllowedCharacters
        self.disallowedCharacters = disallowedCharacters
    }

    /// 校验编辑中的完整内容。空文本、尚未结束的小数输入不代表可提交的业务值。
    public func accepts(_ text: String) -> Bool {
        var remaining = maximumLength.map { max(0, $0) } ?? Int.max
        if mode == .phone { remaining = min(remaining, 11) }

        var seenSeparator = false
        var fractionalCount = 0
        for (index, character) in text.enumerated() {
            guard !disallowedCharacters.contains(character) else { return false }
            let isASCII = character.unicodeScalars.allSatisfy { $0.value < 128 }
            let width = lengthCounting == .nonASCIIAsTwo && !isASCII ? 2 : 1
            guard remaining >= width else { return false }
            remaining -= width

            switch mode {
            case .text:
                guard allowsSpecialCharacters || character.isLetter || character.isNumber
                    || additionalAllowedCharacters.contains(character) else { return false }
            case .digits, .phone:
                guard Self.isDigit(character) else { return false }
            case .password:
                guard (isASCII && (character.isLetter || Self.isDigit(character)))
                    || additionalAllowedCharacters.contains(character) else { return false }
            case let .decimal(fractionDigits, allowsLeadingSeparator, separator):
                // 分隔符必须独立于数字，避免同一字符具有两种含义。
                guard !Self.isDigit(separator), !separator.isWhitespace,
                      !separator.isLetter else { return false }
                if character == separator {
                    guard fractionDigits > 0, !seenSeparator,
                          index > 0 || allowsLeadingSeparator else { return false }
                    seenSeparator = true
                } else {
                    guard Self.isDigit(character) else { return false }
                    if seenSeparator {
                        fractionalCount += 1
                        guard fractionalCount <= fractionDigits else { return false }
                    }
                }
            }
        }
        return true
    }

    private static func isDigit(_ character: Character) -> Bool {
        guard character.unicodeScalars.count == 1,
              let scalar = character.unicodeScalars.first else { return false }
        return (48...57).contains(scalar.value)
    }
}
