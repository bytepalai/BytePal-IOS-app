//
//  BytePalSecureTextField.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/12/20.
//

// Password field with a title above it. No screen uses it for now.
// The Xcode project looks for this file outside of the repo (BytePal_Fiver_UI), so this copy is not compiled.
import SwiftUI

// text is the value typed by the user, shared with the parent view
struct BytePalSecureTextField: View {
    
    var title: String
    var textFieldPlaceHolder: String
    @Binding var text: String
    
    var body: some View {
        ZStack {
            TransparentRoundedBackgroundView(cornerRadius: cornerRadius)
            
            VStack(alignment: .leading) {
                Text(title)
                    .fontWeight(.semibold)
                    .foregroundColor(.appFontColorBlack)
                // Hides the characters typed by the user
                SecureField(textFieldPlaceHolder, text: $text)
            }
            .padding()
        }
        .frame(height: viewHeight, alignment: .center)
    }
    
    // Size in points
    //MARK: constant
    let cornerRadius: CGFloat = 15.0
    let viewHeight: CGFloat = 75
}

// Preview for Xcode only
struct BytePalSecureTextField_Previews: PreviewProvider {
    
    @State static var text = ""
    
    static var previews: some View {
        BytePalSecureTextField(title: "Title", textFieldPlaceHolder: "placeholder", text: $text)
            .previewLayout(.sizeThatFits)
    }
}
