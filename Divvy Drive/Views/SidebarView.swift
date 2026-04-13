//
//  SidebarView.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 23.07.2025.
//

import SwiftUI

struct SidebarRoundedView: View {
    @Binding var showSidebar: Bool
    @Binding var selectedSection: String
    @State private var expandedSection: String?
    
    var selectedFolderPath: Binding<String>
    var onNavigate: (String) -> Void
    var onLogout: () -> Void



    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer().frame(height: 60) // Yukarıdan boşluk

            sidebarButton(title: "My Drive", icon: "folder")
            sidebarButton(title: "Shared", icon: "person.2")

            expandableMenu(
                title: "Media",
                icon: "play.rectangle",
                children: [
                    ("Photo", "photo"),
                    ("Video", "video"),
                    ("Audio", "waveform")
                ]
            )

            expandableMenu(
                title: "Documents",
                icon: "doc.text",
                children: [
                    ("Text Files", "doc.plaintext"),
                    ("Spreadsheets", "tablecells"),
                    ("Presentations", "list.bullet.rectangle"),
                    ("PDF Files", "doc.richtext"),
                    ("Forms", "chart.bar.doc.horizontal")
                ]
            )


            Divider().padding(.vertical, 8)

            sidebarButton(title: "Settings", icon: "gear")
            sidebarButton(title: "Logout", icon: "rectangle.portrait.and.arrow.right")

            Spacer()
        }
        .padding(.horizontal, 16)
        .frame(width: 260, height: UIScreen.main.bounds.height)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(red: 0/255, green: 127/255, blue: 174/255))
                .shadow(radius: 5)
        )
        .ignoresSafeArea()
    }

    func sidebarButton(title: String, icon: String) -> some View {
        Button(action: {
            withAnimation {
                selectedSection = title
                showSidebar = false

                if title == "My Drive" {
                    selectedFolderPath.wrappedValue = ""
                    onNavigate("")
                } else if title == "Logout" {
                    onLogout()
                }
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                Text(title)
            }
            .foregroundColor(.white)
        }
    }

    //Media, Documents
    @ViewBuilder
    func expandableMenu(title: String, icon: String, children: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.white)

                //Text on the left
                Button(action: {
                    withAnimation {
                        selectedSection = title
                        showSidebar = false
                    }
                }) {
                    Text(title)
                        .foregroundColor(.white)
                }

                Spacer()

                //Right Arrow
                Button(action: {
                    withAnimation {
                        expandedSection = (expandedSection == title) ? nil : title
                    }
                }) {
                    Image(systemName: "chevron.right")
                        .rotationEffect(.degrees(expandedSection == title ? 90 : 0))
                        .foregroundColor(.white)
                        .animation(.easeInOut, value: expandedSection == title)
                }
            }

            if expandedSection == title {
                ForEach(children, id: \.0) { (label, icon) in
                    Button(action: {
                        withAnimation {
                            selectedSection = label
                            selectedFolderPath.wrappedValue = "\(title)/\(label)"
                            onNavigate("\(title)/\(label)")
                            showSidebar = false
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: icon)
                                .font(.subheadline)
                            Text(label)
                                .font(.subheadline)
                        }
                        .padding(.leading, 28)
                        .foregroundColor(.white)
                    }
                }
            }
        }
    }
}


