//
//  BytePalTextFieldView.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/12/20.
//

// Text field with a title above it, and the white background shared by the form fields.
// The text field is only used by AccountSettingsOnly.swift.
// The Xcode project looks for this file outside of the repo (BytePal_Fiver_UI), so this copy is not compiled.
import SwiftUI


// text is the value typed by the user, shared with the parent view
struct BytePalTextFieldView: View {
    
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
                TextField(textFieldPlaceHolder, text: $text)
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
struct BytePalTextFieldView_Previews: PreviewProvider {
    @State static var text = ""
    
    static var previews: some View {
        BytePalTextFieldView(title: "Title", textFieldPlaceHolder: "placeholder", text: $text)
            .previewLayout(.sizeThatFits)
    }
}

// White transparent rectangle behind each field
struct TransparentRoundedBackgroundView: View {
    var cornerRadius: CGFloat
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .foregroundColor(.appTranspatentWhite)
    }
}
