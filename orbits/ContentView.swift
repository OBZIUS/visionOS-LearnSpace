import SwiftUI
import RealityKit

// Store per-entity orbit speed (radians / second)
struct OrbitComponent: Component {
    var speed: Float
}

struct ContentView: View {
    // Keep references alive
    @State private var root = Entity()
    @State private var updateSubscription: EventSubscription?

    var body: some View {
        RealityView { content in
            // Add a root so we can find our entities later
            content.add(root)

            // Sun at center
            let sun = ModelEntity(mesh: .generateSphere(radius: 0.2))
            sun.model?.materials = [SimpleMaterial(color: .yellow, isMetallic: false)]
            root.addChild(sun)

            // Orbital radii (scaled for visualization)
            let orbitRadii: [Float] = [0.4, 0.7, 1.0, 1.5, 2.5, 3.5, 4.5, 5.5]

            // Colors for planets (placeholders)
            let planetColors: [UIColor] = [
                .gray, .orange, .blue, .red,
                .brown, .yellow, .cyan, .purple
            ]

            for (index, radius) in orbitRadii.enumerated() {
                // Orbit ring (flat cylinder) — NOTE: height first, then radius ✅
                let orbit = ModelEntity(mesh: .generateCylinder(height: 0.001, radius: radius))
                orbit.model?.materials = [SimpleMaterial(color: .white.withAlphaComponent(0.3), isMetallic: false)]
                orbit.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0]) // lay flat
                root.addChild(orbit)

                // Planet placeholder
                let planet = ModelEntity(mesh: .generateSphere(radius: 0.05))
                planet.model?.materials = [SimpleMaterial(color: planetColors[index], isMetallic: false)]

                // Orbit anchor that will rotate
                let orbitAnchor = Entity()
                orbitAnchor.addChild(planet)
                planet.position = [radius, 0, 0]
                root.addChild(orbitAnchor)

                // Give each anchor an angular speed (one loop every (index+1)*5 seconds)
                let secondsPerOrbit = Double((index + 1) * 5)
                let speed = Float((2.0 * .pi) / secondsPerOrbit) // radians per second
                orbitAnchor.components.set(OrbitComponent(speed: speed))
            }

            // Subscribe once to per-frame updates and rotate anchors
            updateSubscription = content.subscribe(to: SceneEvents.Update.self) { event in
                let dt = Float(event.deltaTime)
                for child in root.children {
                    if let orbit = child.components[OrbitComponent.self] {
                        let dAngle = orbit.speed * dt
                        child.transform.rotation = simd_mul(
                            child.transform.rotation,
                            simd_quatf(angle: dAngle, axis: [0, 1, 0])
                        )
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

