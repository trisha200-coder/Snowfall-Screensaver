//
//  SnowOverlayWindow.swift
//  Snowfall Simulation
//
//  Created by Trisha Patil on 22.11.2026.
//
import AppKit
import SwiftUI
import SpriteKit
class SnowOverlayWindow: NSWindow {

    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
//choosing the overlay 
        level = NSWindow.Level(
            rawValue: Int(CGWindowLevelForKey(.desktopWindow)) + 1
        )

        ignoresMouseEvents = true

        collectionBehavior = [
            .canJoinAllSpaces,
            .stationary,
            .ignoresCycle
        ]

        setFrame(screen.frame, display: true)
    }
}
class SnowOverlayManager {

    static let shared = SnowOverlayManager()

    private var overlayWindow: SnowOverlayWindow?

    func showOverlay() {
        guard let screen = NSScreen.main else { return }

        let window = SnowOverlayWindow(screen: screen)

        let skView = SKView(
            frame: CGRect(origin: .zero, size: screen.frame.size)
        )

        skView.allowsTransparency = true
        skView.wantsLayer = true
        skView.layer?.backgroundColor = NSColor.clear.cgColor

        let scene = SnowSimulation(size: screen.frame.size)
        scene.scaleMode = .resizeFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        skView.presentScene(scene)
        window.contentView = skView

        window.orderFrontRegardless()

        overlayWindow = window
    }
}
