//
//  HomeController.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Helpers of the home screen.
import Foundation
import SwiftUI

// The functions of the screen
extension HomeView {
    
}

// Not used by the screen
class HomeController {
    // Text of a card for the given type, an unknown type gives an error text
    func textHomeViewCard(type: String, message: String) -> String {
//        let number: NumberController = NumberController()
        
//        if type == "typing" {
//            let number: NumberController = NumberController()
//            var messagesLeftText: String = ""
//            messagesLeftText = number.commaSeperatedNumber(num: messages.getMessagesLeft())
//            return messagesLeftText
//        } else if type == "female user" {
//            return message
//        } else if type == "BytePal" {
//            return message
//        }
        
        return "Error invalid HomeView Card type: received '\(type)'"
    }
}
