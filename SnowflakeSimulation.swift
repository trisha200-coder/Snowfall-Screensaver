//
//  SnowflakeSimulation.swift
//  Snowfall Simulation
//
//  Created by Trisha Patil on 21.11.2026.
//



import SpriteKit
import AppKit
struct SnowParticle {
    let node: SKNode
    var fadeProgress: CGFloat
    var speed: CGFloat
    var swayAmplitude: CGFloat
    var swayFrequency: CGFloat
    var rotationSpeed: CGFloat
    var phase: CGFloat
    var baseX: CGFloat
  
    let depth: CGFloat
}
struct SnowSurface {
    let minX: CGFloat
    let maxX: CGFloat
    let topY: CGFloat
    
}

class SnowSimulation: SKScene {

    private var particles: [SnowParticle] = []
    private let particleCount = 220
    private var widgetSnowLayers: [SKShapeNode?] = []
    private let maxSnowHeight: CGFloat = 1000
    private var lastUpdateTime: TimeInterval = 0
    
    //drawing snow on widgets
    private func drawWidgetSnow(at index: Int) {
        guard widgetSurfaces.indices.contains(index),
                  widgetSnowHeights.indices.contains(index),
                  widgetSnowLayers.indices.contains(index) else {
                print("Invalid widget snow index:", index)
                print("Surfaces:", widgetSurfaces.count)
                print("Heights:", widgetSnowHeights.count)
                print("Layers:", widgetSnowLayers.count)
                return
            }

        let surface = widgetSurfaces[index]
        let heights = widgetSnowHeights[index]

        let sectionWidth = (surface.maxX - surface.minX)
            / CGFloat(heights.count)

        let path = CGMutablePath()

        path.move(to: CGPoint(
            x: surface.minX,
            y: surface.topY
        ))

        for section in 0..<heights.count {
            let x = surface.minX + CGFloat(section) * sectionWidth
            let y = surface.topY + heights[section]

            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(
            x: surface.maxX,
            y: surface.topY
        ))

        path.closeSubpath()

        if let snowLayer = widgetSnowLayers[index] {
            snowLayer.path = path
        } else {
            let snow = SKShapeNode(path: path)

            snow.fillColor = SKColor(
                red: 0.85,
                green: 0.92,
                blue: 1.0,
                alpha: 1.0
            )

            snow.strokeColor = .clear
            snow.zPosition = 1001

            addChild(snow)
            widgetSnowLayers[index] = snow
        }
    }
    //checking widgets existence
    private func checkWidgetCollision(
        previousY: CGFloat,
        currentPosition: CGPoint
    ) -> SnowSurface? {

        for surface in widgetSurfaces {

            let crossedTopEdge =
                previousY >= surface.topY &&
                currentPosition.y <= surface.topY

            let withinHorizontalBounds =
                currentPosition.x >= surface.minX &&
                currentPosition.x <= surface.maxX

            if crossedTopEdge && withinHorizontalBounds {
                return surface
            }
        }

        return nil
    }
    
    
    // accumulation on widgets
    private func accumulateWidgetSnow(
        on surfaceIndex: Int,
        at x: CGFloat
        
    )
    
    {
        let surface = widgetSurfaces[surfaceIndex]
        let heights = widgetSnowHeights[surfaceIndex]

        let sectionWidth = (surface.maxX - surface.minX)
            / CGFloat(heights.count)

        let position = (x - surface.minX) / sectionWidth
        let centerIndex = min(
            max(Int(position), 0),
            heights.count - 1
        )

        let moundRadius = 3
        let snowAmount: CGFloat = 1

        let start = max(centerIndex - moundRadius, 0)
        let end = min(centerIndex + moundRadius, heights.count - 1)

        for section in start...end {
            let distance = CGFloat(abs(section - centerIndex))
            let angle = Double.pi * Double(distance) / Double(moundRadius)
            let weight = CGFloat(0.5 * (1 + cos(angle)))

            widgetSnowHeights[surfaceIndex][section] = min(
                widgetSnowHeights[surfaceIndex][section] + snowAmount * weight,
                maxSnowHeight
            )
        }
        drawWidgetSnow(at: surfaceIndex)
    }
    // MARK: - Wind

    private var wind: CGFloat = 0
    private var snowLayer: SKShapeNode?

    private let snowSectionCount = 80
    private var snowHeights: [CGFloat] = Array(repeating: 0, count: 80)
    // Snow clearing interaction
    private var isHoldingSnow = false
    private var snowHoldDuration: CGFloat = 0
    private let snowHoldThreshold: CGFloat = 0.5
    private var hasTriggeredSnowPoof = false
    
    private var widgetSurfaces: [SnowSurface] = []
    private var widgetSnowHeights: [[CGFloat]] = []
    private let windStrength: CGFloat = 15
//executing on scree
    override func didMove(to view: SKView) {
       
            backgroundColor = .clear
 
            createSnowfall()
            createSnowLayer()
            detectWindows()
    }

    
    // create snowlayer
    
    // MARK: - Create Snowflakes

    private func createSnowfall() {
        let extend = size.width + 400
        let sectionWidth = extend / CGFloat(particleCount)

        var horizontalPositions = (0..<particleCount).map { index in
            -extend / 2 +
            (CGFloat(index) * sectionWidth) +
            CGFloat.random(in: 0...sectionWidth)
        }

        horizontalPositions.shuffle()
        
        for index in 0..<particleCount {

            let isCrystal = Bool.random()

            let crystal: SKNode

            if isCrystal {
                crystal = CrystalGenerator.createCrystal()
            } else {
                let circle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...15))
                circle.fillColor = .white
                circle.strokeColor = .clear
                crystal = circle
            }

            // Depth: 0 = far away, 1 = close to us
            let depth = CGFloat.random(in: 0...1)
            let adjustedDepth = pow(depth, 2.0)

            // Larger flakes appear closer
            let scale = 0.07 + depth * 0.22
            crystal.setScale(scale)

            // Near flakes are brighter
            crystal.alpha = 0.25 + adjustedDepth * 0.75

            // Position randomly across the screen
            let randomX = horizontalPositions[index]

            let randomY = size.height / 2 + 500
            //print("Scene height:", size.height, "Spawn Y:", randomY)
            crystal.position = CGPoint(x: randomX, y: randomY)

            // Near flakes are rendered above distant flakes
            crystal.zPosition = depth

            addChild(crystal)

            // Particle properties are influenced by depth
            let particle = SnowParticle(
                node: crystal,
                fadeProgress: 0.5,
                speed: 10 + adjustedDepth * 25,
                swayAmplitude: 5 + adjustedDepth * 15,
                swayFrequency: 0.4 + adjustedDepth * 1.2,
                rotationSpeed: CGFloat.random(in: -1.0...1.0),
                phase: CGFloat.random(in: 0...(CGFloat.pi * 2)),
                baseX: randomX,
                depth: adjustedDepth
                
            )

            particles.append(particle)
        }
    }
    
    // MARK: - Animation

    override func update(_ currentTime: TimeInterval) {
        
        let deltaTime: CGFloat
        
        if lastUpdateTime == 0 {
            deltaTime = 0
        } else {
            deltaTime = CGFloat(currentTime - lastUpdateTime)
        }
        
        lastUpdateTime = currentTime
        wind = sin(CGFloat(currentTime) * 0.08) * 5
        
        // Avoid large jumps if animation pauses
        let dt = min(deltaTime, 0.05)
        if isHoldingSnow && !hasTriggeredSnowPoof {
            snowHoldDuration += dt
            if snowHoldDuration >= snowHoldThreshold {
                    hasTriggeredSnowPoof = true
                    
                }
        }
        
        for index in particles.indices {
            
            var particle = particles[index]
            
            let previousY = particle.node.position.y
            // Falling motion
            particle.node.position.y -= particle.speed * dt
            //identifying widget
            if let surface = checkWidgetCollision(
                previousY: previousY,
                currentPosition: particle.node.position
            ) {
                if let surfaceIndex = widgetSurfaces.firstIndex(where: {
                    $0.minX == surface.minX &&
                    $0.maxX == surface.maxX &&
                    $0.topY == surface.topY
                }) {
                    accumulateWidgetSnow(
                        on: surfaceIndex,
                        at: particle.node.position.x
                    )
                    print(
                        "Widget:", surfaceIndex,
                        "Snow accumulated:",
                        widgetSnowHeights[surfaceIndex].max() ?? 0
                    )
                }

                particle.node.position.y = surface.topY
                particle.node.alpha = 1.0

                particle.node.position.y = size.height / 2 + 20
                particle.baseX = CGFloat.random(
                    in: -size.width / 2...size.width / 2
                )
                particle.node.position.x = particle.baseX

                particles[index] = particle
                continue
            }
            
            // Gentle sideways movement
            // Individual sideways sway
            let individualSway =
            sin(CGFloat(currentTime) * particle.swayFrequency + particle.phase)
            * particle.swayAmplitude
            
            // Shared wind movement
            particle.baseX += wind * dt
            
            particle.node.position.x = particle.baseX + individualSway
            
            // Rotation
            particle.node.zRotation += particle.rotationSpeed * dt
        
            // Respawn at the top
            // Snowflake landing
            // Respawn snowflake at the top
            // Check whether the snowflake has reached the snow surface
            let spawnWidth = size.width + 700
            let sectionWidth = spawnWidth / CGFloat(snowSectionCount)

            let xOffset = particle.node.position.x + size.width / 2
            let sectionIndex = Int(xOffset / sectionWidth)

            let clampedIndex = min(
                max(sectionIndex, 0),
                snowSectionCount - 1
            )

            let landingY = snowSurfaceHeight(at: particle.node.position.x)
            let fadeDistance: CGFloat = 20

            let distanceToGround = particle.node.position.y - landingY

            let fadeFactor = min(max(distanceToGround / fadeDistance, 0), 1)

            particle.node.alpha = fadeFactor
            // If the snowflake reaches the snow surface
            if particle.node.position.y < landingY {

                // Add a small amount of snow to this section
                let moundRadius = 4
                let snowAmount: CGFloat = 1

                let startSection = max(clampedIndex - moundRadius, 0)
                let endSection = min(clampedIndex + moundRadius, snowSectionCount - 1)

                for section in startSection...endSection {
                    let distance = CGFloat(abs(section - clampedIndex))

                    let angle = Double.pi * Double(distance) / Double(moundRadius)

                    let weight = CGFloat(0.5 * (1 + cos(angle)))

                    snowHeights[section] = min(
                        snowHeights[section] + snowAmount * weight,
                        maxSnowHeight
                    )
                }

                // Redraw the snow layer
                createSnowLayer()

                // Respawn the snowflake at the top
                particle.node.position.y = size.height / 2 + 20

                particle.baseX = CGFloat.random(
                    in: -size.width / 2...size.width / 2
                )

                particle.node.position.x = particle.baseX
            }

            particles[index] = particle
        }
        
    }
    
    // MARK: - Snow Accumulation

    private func snowSurfaceHeight(at x: CGFloat) -> CGFloat {
        let sectionWidth = size.width / CGFloat(snowSectionCount)

        let position = (x + size.width / 2) / sectionWidth

        let leftIndex = min(max(Int(position), 0), snowSectionCount - 1)
        let rightIndex = min(leftIndex + 1, snowSectionCount - 1)

        let fraction = min(max(position - CGFloat(leftIndex), 0), 0.5)

        let leftHeight = snowHeights[leftIndex]
        let rightHeight = snowHeights[rightIndex]

        let interpolatedHeight = leftHeight + (rightHeight - leftHeight) * fraction

        return -size.height / 2 + interpolatedHeight
    }

        private func createSnowLayer() {
            let bottomY = -size.height / 2
            let s = size.width + 700
    
            let sectionWidth = s / CGFloat(snowSectionCount)
            let smoothedHeights = (0..<snowSectionCount).map { index -> CGFloat in
                print("Sections:", snowSectionCount, "| Height array:", snowHeights.count)
                let left2 = snowHeights[max(index - 2, 0)]
                let left1 = snowHeights[max(index - 1, 0)]
                let center = snowHeights[index]
                let right1 = snowHeights[min(index + 1, snowSectionCount - 1)]
                print("Current index:", index)
                let right2 = snowHeights[min(index + 2, snowSectionCount - 1)]

                return (left2 + left1 * 2 + center * 3 + right1 * 2 + right2) / 9
            }
            let path = CGMutablePath()

            // Start at the bottom-left corner
            path.move(to: CGPoint(x: -size.width / 2, y: bottomY))

            // Move up to the snow height of the first section
            path.addLine(to: CGPoint(
                x: -size.width / 2,
                y: bottomY + smoothedHeights[0]
            ))

            // Draw the uneven upper surface of the snow
            for index in 0..<snowSectionCount {
                let x = -size.width / 2 + CGFloat(index + 1) * sectionWidth
                let y = bottomY + snowHeights[index]

                path.addLine(to: CGPoint(x: x, y: y))
            }

            // Close the shape along the bottom
            path.addLine(to: CGPoint(x: size.width / 2, y: bottomY))
            path.closeSubpath()

            if let snowLayer {
                snowLayer.path = path
            } else {
                let snow = SKShapeNode(path: path)

                snow.fillColor = SKColor(
                    red: 0.85,
                    green: 0.92,
                    blue: 1.0,
                    alpha: 1.0
                )

                snow.strokeColor = .clear
                snow.zPosition = 1000

                addChild(snow)
                snowLayer = snow
            }
        }
    // detectionnn!
    private func detectWindows() {
        let windowList = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly],
            kCGNullWindowID
        ) as? [[String: Any]] ?? []
        print("Screen frame:", NSScreen.main?.frame ?? .zero)
        print("Scene size:", size)
        
        widgetSurfaces.removeAll()
        widgetSnowHeights.removeAll()
        for window in windowList {
            guard let bounds = window[kCGWindowBounds as String] as? NSDictionary,
                  let owner = window[kCGWindowOwnerName as String] as? String
                   
            else {
                continue
            }

            if owner == "Notification Centre" {
                guard let rect = CGRect(
                    dictionaryRepresentation: bounds as CFDictionary
                ) else {
                    continue
                }

                let spriteTopY = size.height - rect.maxY
                let surface = SnowSurface(
                    minX: rect.minX,
                    maxX: rect.maxX,
                    topY: spriteTopY
                )

                widgetSurfaces.append(surface)
                let sectionCount = max(Int(rect.width / 8), 1)

                widgetSnowHeights.append(
                    Array(repeating: 0, count: sectionCount)
                )
                widgetSnowLayers.append(nil)
                print(
                    "WIDGET SURFACE:",
                    "X:", rect.minX, "to", rect.maxX,
                    "| SpriteKit Y:", spriteTopY
                )
            }
        }
        print("Total widget surfaces:", widgetSurfaces.count)

        for surface in widgetSurfaces {
            print(
                "Surface:",
                surface.minX,
                surface.maxX,
                surface.topY
            )
        }
        
    }
    
    
    
}
