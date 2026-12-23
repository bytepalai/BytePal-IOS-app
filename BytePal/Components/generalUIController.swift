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
    
    // Indicate wether this is the firs time the app has been launched
    class func isFirstLaunch() -> Bool {
        
        if !UserDefaults.standard.bool(forKey: "hasBeenLaunchedBeforeFlag") {
            UserDefaults.standard.set(true, forKey: "hasBeenLaunchedBeforeFlag")
            UserDefaults.standard.synchronize()
            return true
        }
        return false
    }
    
}
