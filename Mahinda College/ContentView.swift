//
//  ContentView.swift
//  Mahinda College
//
//  Created by Ravindu Senavirathna on 17/8/25.
//

import SwiftUI

struct ContentView: View {
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            NestedWebView(url: URL(string: "https://oba.mahindacollege.lk")!)
                .navigationBarTitle("Nested WebView", displayMode: .inline)
        }
    }
}

#Preview {
    ContentView()
}
