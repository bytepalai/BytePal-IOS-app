//
//  NetworkConnection.swift
//  BytePal
//
//  Created by Scott Hom on 7/10/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test page showing if the phone has a network, not used. The app uses NetworkStatus in NetworkingController.swift.
import SwiftUI
import Network

// Page with the state of the connection and a button to start watching it
struct NetworkConnection: View {
    @State var connectionStatus: Bool = true
    @State var cellularDataStatus: Bool = true
    let monitor = NWPathMonitor()
    
    // Watching the network. IOS calls the handler each time it changes
    func checkNetworkStatus() {
        self.monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
                self.connectionStatus = true
            } else {
                self.connectionStatus = false
            }

            // isExpensive is true on cellular data or on a personal hotspot
            self.cellularDataStatus = path.isExpensive ? true : false
        }
        // The handler runs on this queue and changes the state of the view from there, not on the main thread
        let queue = DispatchQueue(label: "Monitor")
        self.monitor.start(queue: queue)
    }
    // Only prints, used to check that the page is not blocked
    func press() {
        print("Press")
    }
    
    var body: some View {
        VStack {
            connectionStatus ? Text("Connection Status: Connected") : Text("Connection Status: NOT Connected")
            cellularDataStatus ? Text("Cellular Data Connection Status: using") : Text("Cellular Data Connection Status: NOT being used")
            Button(action: {
                print("Button pressed")
                self.checkNetworkStatus()
            }){
                Text("Update")
            }
            Button(action: {
                print("Button pressed")
                self.press()
            }){
                Text("Press")
            }
        }
    }
}

// Preview for Xcode only
struct NetworkConnection_Previews: PreviewProvider {
    static var previews: some View {
        NetworkConnection()
    }
}
