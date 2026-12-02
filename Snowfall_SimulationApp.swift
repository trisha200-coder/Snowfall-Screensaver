//
//  Snowfall_SimulationApp.swift
//  Snowfall Simulation
//
//  Created by Trisha Patil on 21.11.2026.
//

import SwiftUI
import AppKit
struct TransparentWindow: NSViewRepresentable {

    func makeNSView(context: Context) -> NSView {
        TransparentNSView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        configureWindow(nsView)
    }

    private func configureWindow(_ view: NSView) {
        guard let window = view.window else { return }

        window.isOpaque = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.hidesOnDeactivate = false
        window.backgroundColor = .clear
        window.hasShadow = false

        window.contentView?.wantsLayer = true
        window.contentView?.layer?.backgroundColor = NSColor.clear.cgColor
    }

    class TransparentNSView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()

            guard let window = self.window else { return }
            window.level = NSWindow.Level(
                rawValue: Int(CGWindowLevelForKey(.desktopWindow)) + 2
            )
            window.hidesOnDeactivate = false
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = false

            window.contentView?.wantsLayer = true
            window.contentView?.layer?.backgroundColor = NSColor.clear.cgColor

            DispatchQueue.main.async {
                guard let screen = window.screen ?? NSScreen.main else {
                    return
                }

                window.setFrame(
                    screen.frame,
                    display: true,
                    animate: false
                )
            }
        }
    }
}
@main
struct Snowfall_SimulationApp: App {
    init() {
            SnowOverlayManager.shared.showOverlay()
        }
    var body: some Scene {
        WindowGroup {
            ContentView()
                .background(TransparentWindow())
        }
        .windowStyle(.hiddenTitleBar)
    }
}
