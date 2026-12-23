//
//  BytePalButton.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/11/20.
//

// Green button of the app with a disabled state. No screen uses it for now.
// The Xcode project looks for this file outside of the repo (BytePal_Fiver_UI), so this copy is not compiled.
import SwiftUI

// buttonTapped is called on a tap, dissabled makes it gray and blocks the taps
struct BytePalButton: View {
    
    var buttonTitle: String
    @Binding var dissabled: Bool
    var buttonTapped: () -> Void
    
    var body: some View {
        
        GeometryReader(content: { geometry in
            Button(action: {
                buttonTapped()
            }, label: {
                Text(buttonTitle)
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
            })
            .frame(width: geometry.size.width, height: 60, alignment: .center)
            .background(dissabled ? Color.appTransparentGray:Color.appGreen)
            .cornerRadius(cornerRadious, antialiased: true)
            .disabled(dissabled)
            .shadow(radius: dissabled ? 1:50)
            .animation(.easeIn)
        })
    }
    
    // Radius of the corners and height in points. The height written in the body is the same 60
    //MARK: Constant and methods
    private let cornerRadious: CGFloat = 8
    private let buttonHeight: CGFloat = 60
}

// Preview for Xcode only
struct BytePalButton_Previews: PreviewProvider {
    
    static var previews: some View {
        BytePalButton(buttonTitle: "MyButton", dissabled: .constant(true)) {
            print("buttonTapped")
        }
    }
}
