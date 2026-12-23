//
//  AppDelegate.swift
//  BytePal
//
//  Created by may on 7/10/20.
//  Copyright © 2020 BytePal. All rights reserved.
//

// Entry point of the IOS app. Starts Pusher Beams and Google sign in, and holds the Core Data stack.
// SceneDelegate.swift takes googleDelegate and persistentContainer from here.
import UIKit
import CoreData
import FBSDKCoreKit
import GoogleSignIn
import PushNotifications

// App delegate. GIDSignInDelegate is implemented here too but the delegate really used is googleDelegate (LoginController.swift)
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, GIDSignInDelegate  {
    
    // Called by IOS at launch. Registers the phone with Pusher Beams and gives Google the client id
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        let result = self.pushNotifications.start(instanceId: "9400f4c9-0860-409a-b5ea-7273af4abe98")
        let result2 = self.pushNotifications.registerForRemoteNotifications()
        try? self.pushNotifications.addDeviceInterest(interest: "hello")
               
        GIDSignIn.sharedInstance().clientID = "1005929182171-0k0i1sqdmet6hk0hrj3b1blfoiiul3op.apps.googleusercontent.com"
        GIDSignIn.sharedInstance().delegate = googleDelegate

        return true
    }
    
    // Lock orientation to portrait
    static var orientationLock = UIInterfaceOrientationMask.portrait

    // Called by IOS each time the phone is turned, portrait is the only allowed orientation
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return AppDelegate.orientationLock
    }
    
    
    // Init push notificaitons
    // Pusher Beams client used for the push notifications
    let pushNotifications = PushNotifications.shared
    
    // Called by IOS with the push token of this phone, passed to Pusher Beams
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        self.pushNotifications.registerDeviceToken(deviceToken)
    }

    // Called when a notification arrives. completionHandler is never called, IOS wants it within 30 seconds
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        self.pushNotifications.handleNotification(userInfo: userInfo)
    }
    
    // Define Google Sign Controller
    
    let googleDelegate: GoogleDelegate = GoogleDelegate()
    
    // Called when Google comes back to the app with its URL. A Facebook URL is not handled here
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any]) -> Bool {
        return GIDSignIn.sharedInstance().handle(url)
    }
    
    // Google sign in handler that is not used, because the delegate is set to googleDelegate above.
    // Would send the Google token and names to /google and print the user_id
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!,
              withError error: Error!) {
      if let error = error {
        if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
          print("The user has not signed in before or they have since signed out.")
        } else {
          print("\(error.localizedDescription)")
        }
        // [START_EXCLUDE silent]
        NotificationCenter.default.post(
          name: Notification.Name(rawValue: "ToggleAuthUINotification"), object: nil, userInfo: nil)
        // [END_EXCLUDE]
        return
      }
      // Perform any operations on signed in user here.
        // Empty string when Google does not give the field
        let idToken = user.authentication.idToken ?? "" // Safe to send to the server
      let fullName = user.profile.name ?? ""          // full name
      let givenName = user.profile.givenName  ?? ""
      let familyName = user.profile.familyName  ?? ""
      let email = user.profile.email  ?? ""
        
      // [START_EXCLUDE]

      // Get userID BytePal API

        // Asking the BytePal server for the user_id, this blocks the current thread until the answer comes
        let bytePalAuth: BytePalAuth = BytePalAuth()
        let BPUserID: String = bytePalAuth.googleLogin(id: idToken, email: email, first_name: givenName, last_name: familyName)

      NotificationCenter.default.post(
        name: Notification.Name(rawValue: "ToggleAuthUINotification"),
        object: nil,
        userInfo: ["statusText": "Signed in user:\n\(fullName)"])
      // [END_EXCLUDE]
    }
    // [END signin_handler]
    
    // Old name of the Google handler, never called by the SDK version in Podfile.lock
    func signIn(signIn: GIDSignIn!, didSignInForUser user: GIDGoogleUser!,
      withError error: NSError!) {
        
        print("------------ USING THIS HANDLER --------")
        
        if (error == nil) {
          print("Callback Success!!!")
        } else {
            print("\(error.localizedDescription)")
        }
    }
    
    // Called when the app is about to be closed. Nothing to clean, the payment observer is never removed
    func applicationWillTerminate(_ application: UIApplication) {
      //IAPManager.shared.stopObserving()
    }

    // MARK: UISceneSession Lifecycle

    // Called by IOS when a window is created, gives the configuration written in Info.plist
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    // Called by IOS when a window is closed for good, nothing to clean here
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    // MARK: - Core Data stack

    // Core Data store named BytePal, holds the entities Message (chat history) and User (user_id, email, names).
    // Stored as a plain sqlite file on the phone. Crashes the app if the store cannot be opened
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "BytePal")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    // Saving the pending Core Data changes. Called by SceneDelegate.swift when the app goes to the background
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

}
