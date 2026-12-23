//
//  KeyboardAvoider.swift
//  BytePal
//
//  Created by may on 7/14/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Watches the keyboard so the chat can move its text field up. Used by MessageHistory.swift.
import SwiftUI

// Publishes the height of the keyboard, the views reading it are drawn again when it changes
final class KeyboardResponder: ObservableObject {
    // Extra points added to the height of the keyboard
    let keyBoardHeight: Int = 144
    private var notificationCenter: NotificationCenter
    @Published private(set) var currentHeight: CGFloat = 0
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

    // Keyboard is coming up, saving its height plus the extra 144 points
    @objc func keyBoardWillShow(notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            currentHeight = keyboardSize.height + CGFloat(keyBoardHeight)
            isUp = true
        }
    }

    // Keyboard is going down, the text field goes back to the bottom
    @objc func keyBoardWillHide(notification: Notification) {
        currentHeight = 0
        isUp = false
    }
}
