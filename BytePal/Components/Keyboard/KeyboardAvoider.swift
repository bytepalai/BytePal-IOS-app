//
//  KeyboardAvoider.swift
//  BytePal
//
//  Created by Scott Hom on 7/14/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Watches the keyboard so the chat can move its text field up. Used by MessageScrollView.swift, MessageBarView.swift and SignupView.swift.
import SwiftUI

// Listens to the keyboard of IOS. The views use currentHeight and isUp to move the text field above it
final class KeyboardResponder: ObservableObject {
    
    // Notification Center Object (similar to observable object)
    private var notificationCenter: NotificationCenter
    
    // Observable Objects
    @Published var currentHeight: CGFloat = 0
    @Published private(set) var isUp: Bool = false
    
    // Listening to the keyboard notifications of IOS
    init(center: NotificationCenter = .default) {
        notificationCenter = center
        notificationCenter.addObserver(self, selector: #selector(keyBoardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(keyBoardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    // Stop listening when the view is gone
    deinit {
        notificationCenter.removeObserver(self)
    }

    // Keyboard is coming up, saving its height
    @objc func keyBoardWillShow(notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            currentHeight = keyboardSize.height
            isUp = true
        }
    }

    // Keyboard is going down, the text field goes back to the bottom
    @objc func keyBoardWillHide(notification: Notification) {
        currentHeight = 0
        isUp = false 
    }
}

// Closes the keyboard from anywhere in the app
extension UIApplication {
    // Force keyboard to go down
    
    // Asks the text field being edited to give up the keyboard
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
