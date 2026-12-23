//
//  Cache.swift
//  BytePal
//
//  Created by Scott Hom on 7/2/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test of NSCache to keep a text in RAM, not used.
import SwiftUI

// Store data in RAM. Data is lost when app is exited. This is for data that is being for  high performance behaviors over a start and exit app period.

// Page to write a text in the cache and read it back
struct Cache: View {
    @State var message: String = ""
    var cache: TextCache = TextCache()
    var body: some View {
        VStack {
            Text("message value: \(message)")
                .padding(16)
            Text("Set Cache")
            TextField("String to be cached", text: $message)
            Button(action: {
                // NSCache only takes objects, so convert the String to NSString
                let messageNSString: NSString = self.message as NSString
                self.cache.set(forKey: "test", text: messageNSString)
                self.message = ""
            }){
                Text("Set")
            }
            
            Text("Get Cache")
            Button(action: {
                // Crashes when nothing was saved before under "test"
                self.message =  self.cache.get(forKey: "test")! as String
            }){
                Text("Get")
            }   
        }
        
    }
}

// Preview for Xcode only
struct Cache_Previews: PreviewProvider {
    static var previews: some View {
        Cache()
    }
}

// Small wrapper around NSCache
class TextCache {
    var cache = NSCache<NSString, NSString>()
    
    // Returns the text saved under this key, nil when it is not there or was removed by IOS
    func get(forKey: String) -> NSString? {
        return cache.object(forKey: NSString(string: forKey))
    }
    
    // Saving the text under this key
    func set(forKey: String, text: NSString) {
        cache.setObject(text, forKey: NSString(string: forKey))
    }
}

// One cache shared by the whole app
extension TextCache {
    private static var textCache = TextCache()
    // Returns the only cache of the app
    static func getImageCache() -> TextCache {
        return textCache
    }
}
