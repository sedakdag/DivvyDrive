//
//  ContentView.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var session: UserSession

    var body: some View {
        if session.isLoggedIn {
            MainView()
        } else {
            LoginView()
        }
    }
}
