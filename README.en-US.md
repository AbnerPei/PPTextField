

### Origin of PPTextField:
> When developing projects, we often encounter various input restrictions. Ultimately, these are all about `UITextField` functionality. However, different companies and features have different requirements. Writing a bunch of delegate methods every time to handle restrictions and string truncation is overly cumbersome. I tend to be lazy and prefer not to rewrite this constantly (this relates to the projects I work on: for example, an entire screen for adding products: **Product Name** `(no special characters allowed)`, **Product Code** `(numbers only, exactly 13 digits)`, **Product Price** `(first character cannot be 0, only one decimal point, keep 2 decimal places, etc.)` **and so on**!). I wanted to see if I could achieve this with just a single property. So, in October last year, I wrote a preliminary version. Yesterday (`2017-03-18`), since I encountered similar needs frequently in recent projects, I reorganized and optimized it, resulting in this improved version.
> > Various restrictions can be flexibly combined. If you encounter any issues, feel free to submit an issue!
#### PPTextField Properties: (I personally think a table works better)
|     Property Name     | Description |    Usage Notes    | 
| :-------: | :--- |:----: | 
| **isClearWhileEditing** | 【1-001】Whether to show the clear button while editing. Defaults to YES. | `None` | 
| **isSpecialCharacter**     | 【1-002】Whether special characters are allowed (default YES, meaning they are allowed)  |  `Special characters: Characters other than numbers, letters, and Chinese characters`|   
| **canInputCharacters**      | 【1-003】Array of allowed input strings [Controls disallowing special characters generally, but allows specific ones if needed]  |   `☠☠Only valid when isSpecialCharacter is NO☠☠ `     
| **canotInputCharacters**      | 【1-004】Array of disallowed input strings   |   `Global restriction, no preconditions `     
| **isOnlyNumber**     | 【1-005】Whether only numbers can be input. Defaults to NO  |    `None `     |   
| **maxNumberCount**      | 【1-006】Maximum count of pure digits. E.g., 11 for phone numbers, 13 for product barcodes.  |   `☠☠Setting maxNumberCount automatically sets isOnlyNumber = YES☠☠ `     
| **isPhoneNumber**      | 【1-007】Whether it's a phone number field  |   ` ☠☠Setting isPhoneNumber automatically sets isOnlyNumber = YES && maxNumberCount == 11. In this case, maxTextLength and maxCharactersLength become invalid☠☠`     
| **isPrice**      | 【1-008】Price field (allows only one ".", keeps 2 decimal places) ◥◤If the first character is 0 and the second is not ".", it automatically inserts a "."◥◤ |   ` ☠☠If isPrice == YES, then isOnlyNumber = NO. Even if isOnlyNumber is set to YES, it has no effect. Also, canotInputCharacters becomes invalid☠☠`     
| **isPriceHeaderPoint**      |   【1-009】Whether the price allows starting with ".". Defaults to NO. Set to YES to allow  |   ` ☠☠Setting isPriceHeaderPoint automatically sets isPrice = YES. In this case, canotInputCharacters becomes invalid☠☠`     
| **isPassword**     | 【1-010】Whether it's a password field (defaults to allowing only letters and numbers)  |    `None `     |   
| **canInputPasswords**      | 【1-011】Array of allowed input strings for the password field [Controls disallowing special characters generally, but allows specific ones if needed]  |   `☠☠Only valid when isPassword is YES ☠☠ `     
| **maxTextLength**     | 【1-012】Maximum length of tf.text (ignores Chinese vs English character length differences)  |    `None `     |   
| **maxCharactersLength**     | 【1-013】Maximum string length (one Chinese character counts as 2, one English character counts as 1 [characters input via Chinese IME count as Chinese])  |    `None `     |   
| **ppTextfieldTextChangedBlock**     | 【2-001】Block callback when the text field's content changes [real-time monitoring of tf text]  |    `Block callback`     |   
| **ppTextFieldEndEditBlock**      | 【2-002】Block callback when editing ends or loses first responder status  |   `Block callback `     
| **ppTextFieldReturnTypeBlock**      | 【2-003】Block callback when the keyboard's return button is tapped  |   `Block callback `     

> A demo example will be updated soon!!!
