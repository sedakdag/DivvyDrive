//
//  Divvy_DriveApp.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 21.07.2025.
//

import SwiftUI

@main
struct Divvy_DriveApp: App {
    @StateObject var session = UserSession.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
        }
    }
}


