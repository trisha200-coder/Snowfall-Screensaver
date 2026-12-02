
import SpriteKit

struct CrystalGenerator {

    static func createCrystal() -> SKNode {

        let crystal = SKNode()
        let path = CGMutablePath()

        let armLength: CGFloat = 100
        let branchLength: CGFloat = 22

        // Create six main arms
        for arm in 0..<6 {

            let angle = CGFloat(arm) * (.pi / 3)

            let direction = CGVector(
                dx: cos(angle),
                dy: sin(angle)
            )

            // Main arm
            let tip = CGPoint(
                x: direction.dx * armLength,
                y: direction.dy * armLength
            )

            path.move(to: .zero)
            path.addLine(to: tip)

            // Branches along each arm
            let branchPositions: [CGFloat] = [0.30, 0.48, 0.66, 0.82]

            for position in branchPositions {

                let branchOrigin = CGPoint(
                    x: direction.dx * armLength * position,
                    y: direction.dy * armLength * position
                )

                // Branches point diagonally from the main arm
                let branchAngles: [CGFloat] = [-CGFloat.pi / 4, CGFloat.pi / 4]

                for branchAngle in branchAngles {

                    let finalAngle = angle + branchAngle

                    let branchTip = CGPoint(
                        x: branchOrigin.x + cos(finalAngle) * branchLength,
                        y: branchOrigin.y + sin(finalAngle) * branchLength
                    )

                    path.move(to: branchOrigin)
                    path.addLine(to: branchTip)
                }
            }

            // Small fork near each arm tip
            let forkOrigin = CGPoint(
                x: direction.dx * armLength * 0.88,
                y: direction.dy * armLength * 0.88
            )

            for forkAngle in [-CGFloat.pi / 5, CGFloat.pi / 5] {

                let finalAngle = angle + forkAngle

                let forkTip = CGPoint(
                    x: forkOrigin.x + cos(finalAngle) * 12,
                    y: forkOrigin.y + sin(finalAngle) * 12
                )

                path.move(to: forkOrigin)
                path.addLine(to: forkTip)
            }
        }

        // Create the crystal's central hexagon
        let centerRadius: CGFloat = 12

        for side in 0..<6 {

            let angle1 = CGFloat(side) * (.pi / 3)
            let angle2 = CGFloat(side + 1) * (.pi / 3)

            let point1 = CGPoint(
                x: cos(angle1) * centerRadius,
                y: sin(angle1) * centerRadius
            )

            let point2 = CGPoint(
                x: cos(angle2) * centerRadius,
                y: sin(angle2) * centerRadius
            )

            path.move(to: point1)
            path.addLine(to: point2)
        }

        // Draw the crystal
        let crystalShape = SKShapeNode(path: path)

        crystalShape.strokeColor = SKColor(
            red: 0.78,
            green: 0.91,
            blue: 1.0,
            alpha: 1.0
        )

        crystalShape.lineWidth = 2.0
        crystalShape.glowWidth = 1.5
        crystalShape.lineCap = .round
        crystalShape.lineJoin = .round

        crystal.addChild(crystalShape)

        return crystal
    }
}

