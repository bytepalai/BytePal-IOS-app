//
//  ObservableObjectModel.swift
//  BytePal
//
//  Created by may on 8/20/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Class for the ObservableObject test, not in the Xcode target.
import Foundation

// The views reading text are drawn again when it changes
class ObsvObj: ObservableObject {
   @Published var text = "Original Text"
}
