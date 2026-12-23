import AVFoundation

/// Plays the synthesized cat sounds from the app bundle.
/// The audio session is `.ambient`, so the sounds respect the silent switch
/// and do not stop the user's music.
@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()

    private var players: [String: AVAudioPlayer] = [:]

    private init() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    func meow() { play("meow") }
    func meowSoft() { play("meow2") }
    func purr() { play("purr") }

    private func play(_ name: String) {
        if let player = players[name] {
            player.currentTime = 0
            player.play()
            return
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.prepareToPlay()
        players[name] = player
        player.play()
    }
}
