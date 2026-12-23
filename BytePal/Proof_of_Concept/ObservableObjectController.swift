//
//  ObservableObjectController.swift
//  BytePal
//
//  Created by may on 8/20/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Function of the ObservableObject test, not in the Xcode target.
import Foundation

// Added to the class of ObservableObjectModel.swift
extension ObsvObj {
    // Changing the text, the view is drawn again
    func changeText(text: String) {
        self.text = text
    }
}
