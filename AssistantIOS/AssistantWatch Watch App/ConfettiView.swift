import SwiftUI

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var offset: CGSize
    var opacity: Double
}

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    
    let colors: [Color] = [.red, .yellow, .blue, .green, .orange, .purple]
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(colors.randomElement() ?? .red)
                        .frame(width: 8, height: 8)
                        .offset(particle.offset)
                        .opacity(particle.opacity)
                }
            }
            .onAppear {
                spawnConfetti(in: geo.size)
            }
        }
        .ignoresSafeArea()
    }
    
    func spawnConfetti(in size: CGSize) {
        // Create a burst of 50 particles with random initial positions.
        particles = (0..<50).map { _ in
            ConfettiParticle(
                offset: CGSize(width: CGFloat.random(in: -size.width/2...size.width/2),
                               height: CGFloat.random(in: -size.height/2...size.height/2)),
                opacity: 1.0
            )
        }
        // Animate particles to fall and fade out.
        withAnimation(.easeOut(duration: 2)) {
            particles = particles.map { particle in
                var newParticle = particle
                newParticle.offset.height += 200
                newParticle.opacity = 0
                return newParticle
            }
        }
    }
}

struct ConfettiView_Previews: PreviewProvider {
    static var previews: some View {
        ConfettiView()
    }
}
