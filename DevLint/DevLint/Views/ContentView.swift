//
//  ContentView.swift
//  DevLint
//
//  Created by CS Prasad on 23/02/25.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var themeManager: ThemeManager

    init(themeManager: ThemeManager) {
        self.themeManager = themeManager
    }

    var body: some View {
        CodeEditorContainer(themeManager: themeManager)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
