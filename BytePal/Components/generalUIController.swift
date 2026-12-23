//
//  generalUIController.swift
//  BytePal
//
//  Created by Scott Hom on 10/26/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Tells if the app is opened for the first time. Used by LoginView.swift.
import SwiftUI

// Saves a flag in UserDefaults, it is deleted when the app is removed from the phone
extension UIApplication {
    // Returns true only the first time, because it sets the flag before returning
    class func isFirstLaunch() -> Bool {
        
        if !UserDefaults.standard.bool(forKey: "hasBeenLaunchedBeforeFlag") {
            UserDefaults.standard.set(true, forKey: "hasBeenLaunchedBeforeFlag")
            UserDefaults.standard.synchronize()
            return true
        }
        return false
    }
}
