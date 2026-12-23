//
//  Size.swift
//  BytePal
//
//  Created by Scott Hom on 10/30/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Height of the message list for each group of iPhone, calculated from the height of the screen.
// Not used by any view yet.
import Foundation
import SwiftUI

// Holds the size of the screen in points and the height given to the message list
struct ViewRelativeSize {
    var height: CGFloat = UIScreen.main.bounds.size.height
    var width: CGFloat = UIScreen.main.bounds.size.width
    var heightMessageHistoryView: CGFloat = CGFloat(0.0)
    var deviceInfo: DeviceInfo = DeviceInfo()
    // Finds the group of this iPhone then sets the height. An iPhone that is not in the list keeps a height of 0
    init() {
        deviceInfo.setDeviceGroup()
        
        switch deviceInfo.deviceSizeGroup {
            case "iPhone12ProMaxDeviceGroup":
                self.setViewConstantsiPhone12ProMaxGroup()
            case "iPhone11ProMaxDeviceGroup":
                self.setViewConstantsiPhone11ProMaxDeviceGroup()
            case "iPhone12DeviceGroup":
                self.setViewConstantsiPhone12DeviceGroup()
            case "iPhone11ProDeviceGroup":
                self.setViewConstantsiPhone11ProDeviceGroup()
            case "iPhone6SPlusDeviceGroup":
                self.setViewConstantsiPhone6SPlusDeviceGroup()
            case "iPhone6SDeviceGroup":
                self.setViewConstantsiPhone6SDeviceGroup()
            default:
                print("Error: BytePal does not support the device group \(deviceInfo.deviceSizeGroup)")
        }
    }
}

// One function per group. The fraction of the screen left for the messages was set by group
extension ViewRelativeSize {
    // 428 x 926 points
    mutating func setViewConstantsiPhone12ProMaxGroup(){
        self.heightMessageHistoryView =  CGFloat(self.height*0.65)
    }
    
    // 414 x 896 points. Uses the full height, the other groups keep between 65% and 83%
    mutating func setViewConstantsiPhone11ProMaxDeviceGroup() {
        self.heightMessageHistoryView =  CGFloat(self.height)
    }
    
    // 390 x 844 points
    mutating func setViewConstantsiPhone12DeviceGroup() {
        self.heightMessageHistoryView =  CGFloat(self.height*0.725)
    }
    
    // 375 x 812 points
    mutating func setViewConstantsiPhone11ProDeviceGroup() {
        self.heightMessageHistoryView =  CGFloat(self.height*0.725)
    }
    
    // 414 x 736 points
    mutating func setViewConstantsiPhone6SPlusDeviceGroup() {
        self.heightMessageHistoryView =  CGFloat(self.height*0.825)
    }
    
    // 375 x 667 points
    mutating func setViewConstantsiPhone6SDeviceGroup() {
        self.heightMessageHistoryView =  CGFloat(self.height*0.825)
    }
}

//struct iPhone12ProMax {
//    let heightScalingFactorMessageHistoryView: Float = 0.650
//}
//
//struct iPhone11ProMax {
//    let heightScalingFactorMessageHistoryView: Float = 0.650
//}
//
//struct iPhone12 {
//    let heightScalingFactorMessageHistoryView: Float = 0.725
//}
//
//struct iPhone11Pro {
//    let heightScalingFactorMessageHistoryView: Float = 0.725
//}
//
//struct iPhone6SPlus {
//    let heightScalingFactorMessageHistoryView: Float = 0.825
//}
//
//struct iPhon6S {
//    let heightScalingFactorMessageHistoryView: Float = 0.825
//}

struct ViewRelativeSize_Previews: PreviewProvider {
    static var previews: some View {
        /*@START_MENU_TOKEN@*/Text("Hello, World!")/*@END_MENU_TOKEN@*/
    }
}
