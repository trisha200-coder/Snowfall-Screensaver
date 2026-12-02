//
//  ContentView.swift
//  Snowfall Simulation
//
//  Created by Trisha Patil on 21.11.2026.
//


import SwiftUI
import SpriteKit

struct ContentView: View {

    private let scene: SKScene = {
        let scene = SnowSimulation(
            size: CGSize(width: 800, height: 600)
        )

        scene.scaleMode = .resizeFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        return scene
    }()

    var body: some View {
        SpriteView(
            scene: scene,
            options: [.allowsTransparency]
        )
        .ignoresSafeArea()
        .background(.clear)
    }
}
