//
//  SceneDelegate.swift
//  AuraTune
//
//  Created by sofia Saldumbide on 2026-11-05.
//

import UIKit

// Configures the app's window and initial storyboard screen for each connected scene.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    // The window that hosts the storyboard's initial view controller.
    var window: UIWindow?


    // Builds the main window when iOS connects a new scene session.
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {

            print("SceneDelegate started")

            guard let windowScene = scene as? UIWindowScene else {
                print("ERROR: Not a UIWindowScene")
                return
            }

            let storyboard = UIStoryboard(name: "Main", bundle: nil)

            guard let initialViewController =
                storyboard.instantiateInitialViewController() else {
                print("ERROR: No initial View Controller found")
                return
            }

            print("Initial View Controller loaded")

            window = UIWindow(windowScene: windowScene)
            window?.rootViewController = initialViewController
            window?.makeKeyAndVisible()

            print("Window displayed")
        
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

