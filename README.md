# PPTextField

纯 Swift + UIKit 的 `UITextField` 子类。支持 iOS 16+，没有第三方依赖。原 Objective-C CocoaPods 版本及其用法见 [旧版 README](README-ObjectiveC.md)。

## Swift Package Manager

在 Xcode 中选择 **File → Add Package Dependencies…**，输入：

```text
https://github.com/AbnerPei/PPTextField.git
```

此 Swift 重写以 **1.0.0** 作为首个稳定版（需维护者创建并推送标签后，以上 URL 才可按版本安装）。本地开发时选择 **Add Local…**，添加仓库根目录并为目标链接 `PPTextField`。

## UIKit 纯代码示例

```swift
import UIKit
import PPTextField

let field = PPTextField(frame: .zero)
field.rules = .init(mode: .decimal(fractionDigits: 2), maximumLength: 12)
field.keyboardType = .decimalPad
field.borderStyle = .roundedRect

field.onTextChanged = { field in
    // 这里只处理通过验证、已提交的输入。不要记录密码或敏感信息。
    // 例如：用 field.text 更新 UI 或表单状态。
}
```

见 [Auto Layout 示例](Examples/PriceViewController.swift)。

### 输入规则

- `.text`（默认）：普通文本。可配置特殊字符和允许/禁止字符集合。
- `.digits`：ASCII 数字 0–9。可结合 `maximumLength`。
- `.phone`：最多 11 位 ASCII 数字，仅约束输入，不验证手机号是否有效。
- `.decimal(...)`：默认使用小数点，允许两位小数，可指定逗号等分隔符；需与键盘/地区选择保持一致。编辑中的空串、`0.` 等不是业务层的最终数值。
- `.password`：默认 ASCII 字母和数字。可添加允许字符；自行设置 `isSecureTextEntry = true`。
- 长度以 Swift `Character` 计算；如需非 ASCII 字素按两位计，可设 `lengthCounting: .nonASCIIAsTwo`。

普通键入、粘贴和全选替换都检查编辑后的完整字符串。非法输入回退到上一条有效文本。中文等输入法的候选文本不提前校验，提交后再验证。使用 `onTextChanged` 读取校验后的编辑结果：原生 `.editingChanged` 的其他 target 不保证在库内部校验以后运行。

代码赋值请用 `setValidatedText(_:notify:)`。原生 `text` 仍可直接赋值，但不自动校验。可同时保留原有 `UITextFieldDelegate`。`onEditingEnded` 和 `onReturn` 分别对应 UIKit 的结束编辑和 Return 事件，具体键盘是否提供 Return 由系统决定。

## 从 Objective-C 版迁移

Swift Package 的 API 不与旧版源码兼容。原来的属性开关改为 `rules.mode`，三个回调改为 `onTextChanged`、`onEditingEnded`、`onReturn`。不再自动改写小数前缀（例如把 `01` 改成 `0.1`），也不再提供内部 assistant。不要给同一 App target 同时链接旧版 Pod 和新版 Swift Package。

## 验证

在 Xcode 中打开根目录的 `Package.swift`，选 iOS 模拟器运行测试。仓库中的 workflow 会在 GitHub Actions 上执行同一套测试。发布前还应在真机手动测试拼音候选提交、粘贴、全选替换、光标、Clear 和 Return；单元测试不覆盖系统键盘的真实事件顺序。

[MIT License](LICENSE)
