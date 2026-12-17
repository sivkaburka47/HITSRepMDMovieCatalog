//
//  AppRouter.swift
//  MDMovieCatalog
//
//  Created by Станислав Дейнекин on 22.10.2024.
//

import UIKit
import SwiftUI

class AppRouter {
    
    private var window: UIWindow?
    private var navigationController: UINavigationController?
    private let appDependency: AppDependency
    
    init(window: UIWindow?, appDependency: AppDependency = AppDependency()) {
        self.window = window
        self.appDependency = appDependency
    }
    
    func start() {
        let welcomeScreenController = WelcomeScreenController(appRouter: self)
        self.navigationController = UINavigationController(rootViewController: welcomeScreenController)
        self.window?.rootViewController = self.navigationController
        self.window?.makeKeyAndVisible()
        if let token = UserDefaults.standard.string(forKey: "authToken"), !token.isEmpty {
            navigateToMain()
        }
    }
    
    func navigateToSignIn() {
        let vm = SignInViewModel(dependencies: appDependency, appRouter: self)
        let signInController = SignInViewController(viewModel: vm)
        self.navigationController?.pushViewController(signInController, animated: true)
    }
    
    func navigateToSignUp() {
        let viewModel = SignUpViewModel(dependencies: appDependency, appRouter: self)
        let signUpController = SignUpViewController(viewModel: viewModel)
        self.navigationController?.pushViewController(signUpController, animated: true)
    }
    
    func navigateToMain() {
        let tabBarController = TabBarCustomViewController(appRouter: self)
        self.navigationController?.pushViewController(tabBarController, animated: true)
        DispatchQueue.main.async {
            self.navigateToFeed()
        }
    }
    
    func navigateToFeed() {
        let feedViewModel = FeedViewModel(appRouter: self)
        let feedViewController = FeedViewController(viewModel: feedViewModel)
        if let tabBarController = self.navigationController?.topViewController as? TabBarCustomViewController {
            tabBarController.displayContentController(feedViewController)
            tabBarController.updateTabBarSelection(selectedIndex: 0)
        }
    }
    
    func navigateToMovies() {
        let moviesViewController = MoviesViewController(appRouter: self)
        if let tabBarController = self.navigationController?.topViewController as? TabBarCustomViewController {
            tabBarController.displayContentController(moviesViewController)
            tabBarController.updateTabBarSelection(selectedIndex: 1)
        }
    }
    
    func navigateToFavourites() {
        let favouritesView = FavouritesViewController()
        let favouritesViewController = UIHostingController(rootView: favouritesView)
        if let tabBarController = self.navigationController?.topViewController as? TabBarCustomViewController {
            tabBarController.displayContentController(favouritesViewController)
            tabBarController.updateTabBarSelection(selectedIndex: 2)
        }
    }
    
    func navigateToProfile() {
        let profileViewController = ProfileViewController(appRouter: self)
        if let tabBarController = self.navigationController?.topViewController as? TabBarCustomViewController {
            tabBarController.displayContentController(profileViewController)
            tabBarController.updateTabBarSelection(selectedIndex: 3)
        }
    }
    
    func navigateToFriends() {
        let viewModel = FriendsViewModel()
        let friendsViewController = FriendsViewController(viewModel: viewModel)
        self.navigationController?.pushViewController(friendsViewController, animated: true)
    }
    
    func logout(forced: Bool = false) {
        UserDefaults.standard.removeObject(forKey: "authToken")
        if forced {
            UserDefaults.standard.removeObject(forKey: "dislikedMovies")
            UserDefaults.standard.removeObject(forKey: "Friends")
        }
        
        start()
    }
    
    
    func navigateToDetails(idRandMovie: String) {
        let viewModel = DetailsViewModel(appRouter: self)
        let detailsView = DetailsView(viewModel: viewModel, idRandMovie: idRandMovie, onBack: { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        })
        let detailsViewController = UIHostingController(rootView: detailsView)
        if let navigationController = self.navigationController {
            navigationController.pushViewController(detailsViewController, animated: true)
        }
    }
}
