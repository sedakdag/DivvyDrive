//
//  MainView.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import SwiftUI

struct MainView: View {
    
    @State private var showSidebar = false
    @State private var showFloatingMenu = false
    @State private var showUserMenu = false
    @State private var showFileImporter = false
    @State private var showCreateFolderAlert = false
    @State private var useChunkUpload = false
    @State private var downloadInProgress = false
    @State private var showRenameFolderAlert = false
    @State private var showMoveFolderAlert = false
    @State private var showRenameFileAlert = false
    @State private var showMoveFileAlert = false
    @State private var isLoading = true
    @State private var showDownloadToast = false
    @State private var showPreview = false

    @State private var selectedSection = "My Drive"
    @State private var selectedFileURL: URL?
    @State private var newFolderName: String = ""
    @State private var selectedFolderPath: String = ""
    @State private var downloadStatusMessage = ""
    @State private var newFolderNameForAction = ""
    @State private var newFileNameForAction = ""
    @State private var moveTargetPath = ""
    @State private var searchText: String = ""
    @State private var downloadToastMessage = ""
    @State private var previewFileURL: URL? = nil
    
    @State private var selectedFolderForAction: Folder?
    @State private var selectedFileForAction: FileItem?

    @State private var files: [FileItem] = []
    @State private var folders: [Folder] = []

    @EnvironmentObject var session: UserSession
    
    struct PressedEffectStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(configuration.isPressed ? Color.gray.opacity(0.2) : Color.clear)
                )
        }
    }
    
    var filteredFiles: [FileItem] {
        
        let base: [FileItem]
        switch selectedSection {
        
        //Media Categories
        case "Photo": base = files.filter { $0.isPhoto }
        case "Video": base = files.filter { $0.isVideo }
        case "Audio": base = files.filter { $0.isAudio }
        case "Media": base = files.filter { $0.isPhoto || $0.isVideo || $0.isAudio }

        //Document Categories
        case "PDF Files": base = files.filter { $0.isPDF }
        case "Documents": base = files.filter {
            $0.isDoc || $0.isPDF || $0.isSpreadsheet || $0.isPresentation || $0.isForm
        }
        case "Spreadsheets": base = files.filter { $0.isSpreadsheet }
        case "Presentations": base = files.filter { $0.isPresentation }
        case "Forms": base = files.filter { $0.isForm }
        case "Text Files": base = files.filter{ $0.isDoc }

        case "My Drive", "Shared": base = files

        default: base = files
        }
        
        if searchText.isEmpty {
                return base
            } else {
                return base.filter { $0.name.lowercased().contains(searchText.lowercased()) }
            }
    }
    
    var isFilteredCategory: Bool {
        //Only show files in these categories
        [
            "Photo", "Video", "Audio",
            "PDF Files", "Text Files", "Spreadsheets", "Presentations", "Forms",
            "Media", "Documents"
        ].contains(selectedSection)
    }
    
    //Searching Purposes
    var filteredFolders: [Folder] {
        if isFilteredCategory {
            return []
        }

        if searchText.isEmpty {
            return folders
        } else {
            return folders.filter { $0.adi.lowercased().contains(searchText.lowercased()) }
        }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            NavigationStack {
                VStack(spacing: 12) {
                    //Upper bar
                    HStack {
                        Button(action: {
                            withAnimation {
                                showSidebar.toggle()
                                showFloatingMenu = false
                            }
                        }) {
                            Image(systemName: "line.3.horizontal")
                                .font(.title2)
                                .foregroundColor(.primary)
                        }

                        Spacer()

                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 30)

                        Spacer()

                        VStack(spacing: 4) {
                            Image(systemName: "person.crop.circle")
                                .font(.title2)
                                .foregroundColor(.primary)

                            Text(session.username)
                                .font(.caption)
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(.horizontal)

                    //Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search...", text: $searchText)
                            .foregroundColor(.primary)
                            .autocapitalization(.none)
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray5))
                    .cornerRadius(10)
                    .padding(.horizontal)

                    ScrollView {
                        //Header (Folders + Go Back if needed)
                        HStack {
                            Text("Folders")
                                .font(.headline)
                            Spacer()
                            if !selectedFolderPath.isEmpty &&
                                !["Media", "Documents", "Photo", "Video", "Audio", "PDF Files", "Spreadsheets", "Forms", "Presentations"].contains(selectedSection) {
                                Button(action: {
                                    if let range = selectedFolderPath.range(of: "/", options: .backwards) {
                                        selectedFolderPath = String(selectedFolderPath[..<range.lowerBound])
                                    } else {
                                        selectedFolderPath = ""
                                    }
                                    refresh(path: selectedFolderPath)
                                }) {
                                    Label("Go Back", systemImage: "chevron.left")
                                        .font(.subheadline)
                                }
                            }
                        }
                        .padding(.horizontal)

                        //Folder Grid
                        if !isFilteredCategory && !folders.isEmpty {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 16) {
                                ForEach(filteredFolders, id: \.id) { folder in
                                    Button(action: {
                                        if selectedFolderPath.isEmpty {
                                            selectedFolderPath = folder.adi
                                        } else {
                                            selectedFolderPath += "/\(folder.adi)"
                                        }
                                        files = []
                                        folders = []
                                        fetchFiles(folderPath: selectedFolderPath)
                                        fetchFoldersInPath(folderPath: selectedFolderPath)
                                    }) {
                                        VStack {
                                            Image(systemName: "folder.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(height: 40)
                                                .foregroundColor(.yellow)
                                            Text(folder.adi)
                                                .font(.caption)
                                                .lineLimit(1)

                                            Menu {
                                                Button("Rename") {
                                                    selectedFolderForAction = folder
                                                    showRenameFolderAlert = true
                                                }
                                                Button("Move") {
                                                    selectedFolderForAction = folder
                                                    showMoveFolderAlert = true
                                                }
                                                Button("Delete", role: .destructive) {
                                                    deleteFolder(folder)
                                                }
                                            } label: {
                                                Image(systemName: "ellipsis")
                                                    .padding(.top, 4)
                                            }
                                        }
                                    }
                                    .buttonStyle(PressedEffectStyle())
                                    .onDrag {
                                        NSItemProvider(object: folder.adi as NSString)
                                    }
                                    .onDrop(of: [.text], isTargeted: nil) { providers in
                                        _ = providers.first?.loadObject(ofClass: String.self) { droppedName, _ in
                                            guard let name = droppedName else { return }

                                            let targetPath = selectedFolderPath.isEmpty ? folder.adi : "\(selectedFolderPath)/\(folder.adi)"

                                            //Try for files
                                            FileService.moveFile(
                                                ticketID: session.ticketID ?? "",
                                                fileName: name,
                                                currentPath: selectedFolderPath,
                                                newPath: targetPath
                                            ) { result in
                                                DispatchQueue.main.async {
                                                    if case .success = result {
                                                        refresh()
                                                    } else {
                                                        //If it is not a file, may be a folder
                                                        FolderService.moveFolder(
                                                            ticketID: session.ticketID ?? "",
                                                            folderName: name,
                                                            currentPath: selectedFolderPath,
                                                            newPath: targetPath
                                                        ) { folderResult in
                                                            DispatchQueue.main.async {
                                                                refresh()
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        return true
                                    }
                                }.id(UUID())
                            }
                            .padding(.horizontal)
                        }

                        //Files Section
                        if !files.isEmpty {
                            HStack {
                                Text("Files")
                                    .font(.headline)
                                Spacer()
                            }
                            .padding(.horizontal)

                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 16) {
                                ForEach(filteredFiles, id: \.id) { file in
                                    VStack {
                                        Image(systemName: "doc.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(height: 40)
                                            .foregroundColor(.blue)
                                        Text(file.name)
                                            .font(.caption)
                                            .lineLimit(1)

                                        Menu {
                                            Button("Rename") {
                                                selectedFileForAction = file
                                                showRenameFileAlert = true
                                            }
                                            Button("Move") {
                                                selectedFileForAction = file
                                                showMoveFileAlert = true
                                            }
                                            Button("Delete", role: .destructive) {
                                                deleteFile(file)
                                            }
                                            Button("Download") {
                                                downloadFileToDevice(file)
                                            }
                                        } label: {
                                            Image(systemName: "ellipsis")
                                                .padding(.top, 4)
                                        }
                                    }.onDrag {
                                        NSItemProvider(object: file.name as NSString)
                                    }
                                    .onTapGesture {
                                        previewFileFromData(file)
                                    }
                                }.id(UUID())
                            }
                            .padding(.horizontal)
                        }

                        if !isLoading && folders.isEmpty && files.isEmpty {
                            VStack {
                                Spacer().frame(height: 100)
                                Image(systemName: "folder")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                    .foregroundColor(.gray)
                                Text("This folder is empty")
                                    .foregroundColor(.gray)
                                    .font(.subheadline)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.top)
            }

            //Sidebar
            if showSidebar {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showSidebar = false
                        }
                    }

                SidebarRoundedView(
                    showSidebar: $showSidebar,
                    selectedSection: $selectedSection,
                    selectedFolderPath: $selectedFolderPath,
                    onNavigate: { path in
                        selectedFolderPath = path
                        fetchFoldersInPath(folderPath: path)
                        fetchFiles(folderPath: path)
                    },
                    onLogout: {
                        session.ticketID = nil
                        session.isLoggedIn = false
                    }
                )
                .transition(.move(edge: .leading))
            }

            //Floating Menu
            if showFloatingMenu {
                VStack(spacing: 12) {
                    Spacer()
                    Button("Create Folder") {
                        showCreateFolderAlert = true
                        showFloatingMenu = false
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)

                    Button("Upload File") {
                        showFileImporter = true
                        showFloatingMenu = false
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    
                    Button("Chunk Upload") {
                        showFileImporter = true
                        useChunkUpload = true
                        showFloatingMenu = false
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)

                }
                .padding(.bottom, 110)
                .padding(.trailing, 30)
                .frame(maxWidth: .infinity, alignment: .bottomTrailing)
                .transition(.move(edge: .trailing))
            }

            //Floating + Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation {
                            showFloatingMenu.toggle()
                        }
                    }) {
                        Image(systemName: "plus")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.blue)
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }
                    .padding(.bottom, 40)
                    .padding(.trailing, 40)
                }
            }
            if showDownloadToast {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Label(downloadToastMessage, systemImage: "checkmark.circle")
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.black.opacity(0.9))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                        Spacer()
                    }
                    .padding(.bottom, 30)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(999)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            showDownloadToast = false
                        }
                    }
                }
            }
        }
        .alert("Rename Folder", isPresented: $showRenameFolderAlert, actions: {
            TextField("New name", text: $newFolderNameForAction)
                .autocapitalization(.none)
                .textInputAutocapitalization(.never)
            Button("Rename", action: renameFolder)
            Button("Cancel", role: .cancel) {}
        })

        .alert("Move Folder", isPresented: $showMoveFolderAlert, actions: {
            TextField("New path", text: $moveTargetPath)
                .autocapitalization(.none)
                .textInputAutocapitalization(.never)
            Button("Move", action: moveFolder)
            Button("Cancel", role: .cancel) {}
        })

        .alert("Rename File", isPresented: $showRenameFileAlert, actions: {
            TextField("New file name", text: $newFileNameForAction)
                .autocapitalization(.none)
                .textInputAutocapitalization(.never)
            Button("Rename", action: renameFile)
            Button("Cancel", role: .cancel) {}
        })

        .alert("Move File", isPresented: $showMoveFileAlert, actions: {
            TextField("New path", text: $moveTargetPath)
                .autocapitalization(.none)
                .textInputAutocapitalization(.never)
            Button("Move", action: moveFile)
            Button("Cancel", role: .cancel) {}
        })

        .alert("New Folder", isPresented: $showCreateFolderAlert, actions: {
            TextField("Folder name", text: $newFolderName)
                .autocapitalization(.none)
                .textInputAutocapitalization(.never)
            Button("Create", action: { createFolder() })
            Button("Cancel", role: .cancel) {}
        })
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.item], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                if let selectedURL = urls.first {
                    if useChunkUpload {
                        uploadChunkedFile(selectedURL)
                    } else {
                        uploadSelectedFile(selectedURL)
                    }
                    useChunkUpload = false
                }
            case .failure(let error):
                print("File import failed: \(error.localizedDescription)")
            }
        }
        .onAppear {
            fetchFolders()
            fetchFiles()
        }
        .sheet(isPresented: $showPreview) {
            if let fileURL = previewFileURL {
                FilePreviewView(fileURL: fileURL)
            }
        }
    }

    func createFolder() {
        guard !newFolderName.isEmpty else { return }
        FolderService.createFolder(ticketID: session.ticketID ?? "", folderName: newFolderName, folderPath: selectedFolderPath) { result in
            DispatchQueue.main.async {
                newFolderName = ""
                refresh(path: selectedFolderPath)
            }
        }
    }
    
    func uploadSelectedFile(_ url: URL) {
        print("📄 Selected file: \(url.lastPathComponent)")
        print("📦 Extension: \(url.pathExtension)")
        do {
            let fileData = try Data(contentsOf: url)
            let fileName = url.lastPathComponent
            FileService.directUpload(ticketID: session.ticketID ?? "", fileName: fileName, fileData: fileData, folderPath: selectedFolderPath) { result in
                switch result {
                case .success:
                    refresh(path: selectedFolderPath)
                case .failure(let error):
                    print("❌ Upload failed: \(error.localizedDescription)")
                }
            }
        } catch {
            print("❌ File read error: \(error.localizedDescription)")
        }
    }

    func fetchFolders() {
        FolderService.getFolders(ticketID: session.ticketID ?? "") { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let list):
                    self.folders = list
                case .failure(let error):
                    print("❌ Failed to fetch folders: \(error.localizedDescription)")
                }
                isLoading = false
            }
        }
    }

    func fetchFoldersInPath(folderPath: String) {
            FolderService.getFolders(ticketID: session.ticketID ?? "", path: folderPath) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let list):
                        self.folders = list
                    case .failure(let error):
                        print("❌ Fetch failed: \(error.localizedDescription)")
                    }
                    isLoading = false
                }
            }
        }
    

    func fetchFiles(folderPath: String = "") {
        FileService.getFiles(ticketID: session.ticketID ?? "", path: folderPath) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let list):
                    self.files = list
                case .failure(let error):
                    print("❌ Failed to fetch files: \(error.localizedDescription)")
                }
                isLoading = false
            }
        }
    }
    
    func refresh(path: String? = nil) {
        let currentPath = path ?? selectedFolderPath

        folders = []
        files = []

        if currentPath.isEmpty {
            fetchFolders()
            fetchFiles()
        } else {
            fetchFoldersInPath(folderPath: currentPath)
            fetchFiles(folderPath: currentPath)
        }
    }


    func renameFolder() {
        guard let folder = selectedFolderForAction else { return }

        var folderPathForRename = selectedFolderPath

        //!!
        if folderPathForRename.hasSuffix("/\(folder.adi)") {
            folderPathForRename = String(folderPathForRename.dropLast(folder.adi.count + 1))
        } else if folderPathForRename == folder.adi {
            folderPathForRename = ""
        }

        print("🔁 Rename folder: \(folder.adi) → \(newFolderNameForAction) @ \(folderPathForRename)")

        FolderService.renameFolder(
            ticketID: session.ticketID ?? "",
            folderName: folder.adi,
            newFolderName: newFolderNameForAction,
            folderPath: folderPathForRename
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    refresh(path: selectedFolderPath)
                case .failure(let error):
                    print("❌ Rename failed: \(error.localizedDescription)")
                }
            }
        }
    }

    func moveFolder() {
        guard let folder = selectedFolderForAction else { return }
        FolderService.moveFolder(ticketID: session.ticketID ?? "", folderName: folder.adi, currentPath: selectedFolderPath, newPath: moveTargetPath) { result in
            DispatchQueue.main.async {
                refresh(path: selectedFolderPath)
            }
        }
    }

    func deleteFolder(_ folder: Folder) {
        FolderService.deleteFolder(ticketID: session.ticketID ?? "", folderName: folder.adi, folderPath: selectedFolderPath) { result in
                DispatchQueue.main.async {
                    refresh(path: selectedFolderPath)
                }
            }
    }

    func renameFile() {
        guard let file = selectedFileForAction else { return }
        FileService.renameFile(ticketID: session.ticketID ?? "", fileName: file.name, newFileName: newFileNameForAction, folderPath: selectedFolderPath) { result in
            DispatchQueue.main.async {
                refresh(path: selectedFolderPath)
            }
        }
    }

    func moveFile() {
        guard let file = selectedFileForAction else { return }
        FileService.moveFile(ticketID: session.ticketID ?? "", fileName: file.name, currentPath: selectedFolderPath, newPath: moveTargetPath) { result in
            DispatchQueue.main.async {
                refresh(path: selectedFolderPath)
            }
        }
    }

    func deleteFile(_ file: FileItem) {
        FileService.deleteFile(ticketID: session.ticketID ?? "", fileName: file.name, folderPath: selectedFolderPath) { result in
            DispatchQueue.main.async {
                refresh(path: selectedFolderPath)
            }
        }
    }
    
    func uploadChunkedFile(_ url: URL) {
        do {
            let fileData = try Data(contentsOf: url)
            let fileName = url.lastPathComponent
            FileService.uploadFileInChunks(
                ticketID: session.ticketID ?? "",
                fileName: fileName,
                fileData: fileData,
                folderPath: selectedFolderPath
            ) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        refresh(path: selectedFolderPath)
                    case .failure(let error):
                        print("❌ Chunk upload failed: \(error.localizedDescription)")
                    }
                }
            }
        } catch {
            print("❌ File read error: \(error.localizedDescription)")
        }
    }
    
    func downloadFileToDevice(_ file: FileItem) {
        downloadInProgress = true
        downloadStatusMessage = "Downloading..."

        FileService.downloadFile(ticketID: session.ticketID ?? "", fileName: file.name, folderPath: selectedFolderPath) { result in
            DispatchQueue.main.async {
                downloadInProgress = false
                switch result {
                case .success(let data):
                    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                    let fileURL = documentsURL.appendingPathComponent(file.name)

                    do {
                        try data.write(to: fileURL)
                        showDownloadToast = true
                        downloadToastMessage = "✅ \(file.name) downloaded"
                    } catch {
                        showDownloadToast = true
                        downloadToastMessage = "❌ Save failed: \(error.localizedDescription)"
                    }

                case .failure(let error):
                    showDownloadToast = true
                    downloadToastMessage = "❌ Download failed: \(error.localizedDescription)"
                }
            }
        }
    }
        
    func previewFileFromData(_ file: FileItem) {
        FileService.downloadFile(ticketID: session.ticketID ?? "", fileName: file.name, folderPath: selectedFolderPath) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    // Geçici dosya konumu
                    let tempDir = FileManager.default.temporaryDirectory
                    let tempFileURL = tempDir.appendingPathComponent(file.name)

                    do {
                        try data.write(to: tempFileURL)
                        previewFileURL = tempFileURL
                        showPreview = true
                    } catch {
                        print("❌ Preview write error: \(error.localizedDescription)")
                    }

                case .failure(let error):
                    print("❌ Preview download error: \(error.localizedDescription)")
                }
            }
        }
    }
}

#Preview {
    MainView().environmentObject(UserSession.shared)
}
