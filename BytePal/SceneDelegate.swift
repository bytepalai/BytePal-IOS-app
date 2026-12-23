//
//  SceneDelegate.swift
//  BytePal
//
//  Created by Scott Hom on 7/10/20.
//  Copyright © 2020 BytePal. All rights reserved.
//

// Creates the window of the IOS app and shows ContentView with the objects shared by every screen.
// Called by IOS after AppDelegate.
import UIKit
import SwiftUI
import GoogleSignIn

// Scene delegate, there is only one window in this app
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    // Window displayed on the phone, created below
    var window: UIWindow?

    // Called when the window is created. Builds the shared objects and shows the first screen, the products are not loaded here
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        
        // Get the managed object context from the shared persistent container.
        // Main thread context of Core Data, given to every view as managedObjectContext
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        
        // List of messages. See ChatView.swift for more information
        let messages = Messages()
        
        // Information on device Group
        let deviceInfo = DeviceInfo()
        
        // PopToRootViewEnvObj (Proof of concept)
        let popToRootView: NavLinkPopToRoot = NavLinkPopToRoot()
        
        // Create Objet to store user ID
        // Get the googleDelegate from AppDelegate
        // user_id, email and names of the logged in user in RAM, starts empty
        let userInformation = UserInformation()
        // Same Google delegate as the one receiving the sign in answer
        let googleDelegate = (UIApplication.shared.delegate as! AppDelegate).googleDelegate
        
        
        // Create the SwiftUI view and set the context as the value for the managedObjectContext environment keyPath.
        // Add `@Environment(\.managedObjectContext)` in the views that will need the context.
        let contentView = ContentView().environment(\.managedObjectContext, context).environmentObject(messages).environmentObject(userInformation).environmentObject(googleDelegate).environmentObject(deviceInfo).environmentObject(popToRootView)

        // Use a UIHostingController as window root view controller.
        if let windowScene = scene as? UIWindowScene {
            let window = UIWindow(windowScene: windowScene)
            // Forcing the light mode, even when the phone is in dark mode
            window.overrideUserInterfaceStyle = .light
            window.rootViewController = UIHostingController(rootView: contentView)
            
            // Set presentingViewControll to rootViewController
            // Google needs a view controller to show its sign in page on top
            GIDSignIn.sharedInstance().presentingViewController = window.rootViewController
            
            self.window = window
            window.makeKeyAndVisible()
        }
    }

    // Nothing to release here
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not neccessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    // Called by IOS when the app is displayed and ready, nothing to do here
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    // Called by IOS before a call or the lock screen covers the app, nothing to do here
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    // Called by IOS when the user comes back to the app, nothing to do here
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    // Called by IOS when the user leaves the app, saves the pending Core Data changes
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.

        // Save changes in the application's managed object context when the application transitions to the background.
        // Saving the chat history not yet written to Core Data
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }


}

