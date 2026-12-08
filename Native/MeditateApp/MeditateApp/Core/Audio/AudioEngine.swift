import Foundation
import AVFoundation
import Combine
import os.log

final class AudioEngine: NSObject, ObservableObject {
    static let shared = AudioEngine()
    
    private let logger = Logger(subsystem: "com.meditate.audio", category: "AudioEngine")
    
    private var engine = AVAudioEngine()
    private var mixer = AVAudioMixerNode()
    private var ambientPlayer: AVAudioPlayerNode?
    private var bellPlayer: AVAudioPlayerNode?
    private var guidedPlayer: AVAudioPlayerNode?
    private var reverb = AVAudioUnitReverb()
    private var masterGain = AVAudioMixerNode()
    
    @Published var isPlaying = false
    @Published var currentAmbient: Sound = .none
    @Published var volume: Float = 0.5
    @Published var isPrepared = false
    
    private var ambientBuffers: [Sound: AVAudioPCMBuffer] = [:]
    private var ambientFiles: [Sound: AVAudioFile] = [:]
    private var proceduralTimer: Timer?
    
    override init() {
        super.init()
        setupAudioSession()
        setupEngine()
        loadSounds()
    }
    
    private func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .allowBluetooth, .allowBluetoothA2DP])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch { logger.error("Audio session setup failed: \(error.localizedDescription)") }
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption), name: AVAudioSession.interruptionNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleRouteChange), name: AVAudioSession.routeChangeNotification, object: nil)
    }
    
    @objc private func handleInterruption(_ notification: Notification) {
        guard let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt, let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }
        switch type {
        case .began: logger.info("Audio interruption began"); pauseAll()
        case .ended:
            guard let optionsValue = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) { logger.info("Audio interruption ended, resuming"); resumeAll() }
        @unknown default: break }
    }
    
    @objc private func handleRouteChange(_ notification: Notification) {
        guard let reasonValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt, let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }
        if reason == .oldDeviceUnavailable && isPlaying { pauseAll() }
    }
    
    private func setupEngine() {
        engine.attach(mixer); engine.attach(reverb); engine.attach(masterGain)
        reverb.loadFactoryPreset(.largeHall); reverb.wetDryMix = 15
        engine.connect(mixer, to: reverb, format: nil)
        engine.connect(reverb, to: masterGain, format: nil)
        engine.connect(masterGain, to: engine.mainMixerNode, format: nil)
        masterGain.outputVolume = 1.0
    }
    
    private func loadSounds() {
        for sound in Sound.allCases where sound != .none {
            if let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "caf", subdirectory: "Sounds") {
                do {
                    let file = try AVAudioFile(forReading: url)
                    ambientFiles[sound] = file
                    let format = file.processingFormat
                    let frameCount = AVAudioFrameCount(file.length)
                    if let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) {
                        try file.read(into: buffer)
                        ambientBuffers[sound] = buffer
                    }
                    logger.info("Loaded sound: \(sound.rawValue)")
                } catch { logger.error("Failed to load \(sound.rawValue): \(error.localizedDescription)") }
            }
        }
        generateProceduralSounds()
        isPrepared = true
    }
    
    private func generateProceduralSounds() { /* Generate procedural sounds */ }
    
    func playAmbient(_ sound: Sound, volume: Float = 0.5) {
        guard sound != .none else { stopAmbient(); return }
        stopAmbient()
        if let buffer = ambientBuffers[sound] { playBuffer(buffer, volume: volume, loop: true) }
        else if let file = ambientFiles[sound] { playFile(file, volume: volume, loop: true) }
        else { playProcedural(sound, volume: volume) }
        currentAmbient = sound; self.volume = volume
    }
    
    func stopAmbient() { ambientPlayer?.stop(); ambientPlayer = nil; proceduralTimer?.invalidate(); proceduralTimer = nil; currentAmbient = .none }
    func setVolume(_ volume: Float) { self.volume = max(0, min(1, volume)); masterGain.outputVolume = self.volume }
    
    func playBell() {
        guard let url = Bundle.main.url(forResource: "bell", withExtension: "caf", subdirectory: "Sounds") else { playSyntheticBell(); return }
        do {
            let file = try AVAudioFile(forReading: url)
            let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length))!
            try file.read(into: buffer)
            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: mixer, format: buffer.format)
            player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
            player.play()
        } catch { logger.error("Bell playback failed: \(error)") }
    }
    
    func playCompletionSound() { playSyntheticChord([523.25, 659.25, 783.99, 1046.50], duration: 2.0) }
    
    func prepareBackgroundAudio() { do { try engine.start(); isPlaying = true } catch { logger.error("Engine start failed: \(error)") } }
    
    private func playBuffer(_ buffer: AVAudioPCMBuffer, volume: Float, loop: Bool) {
        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: mixer, format: buffer.format)
        if loop { player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil) }
        else { player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil) }
        player.volume = volume; player.play(); ambientPlayer = player
    }
    
    private func playFile(_ file: AVAudioFile, volume: Float, loop: Bool) {
        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: mixer, format: file.processingFormat)
        if loop { scheduleFileLoop(player, file: file, volume: volume) }
        else { player.scheduleFile(file, at: nil, completionHandler: nil) }
        player.volume = volume; player.play(); ambientPlayer = player
    }
    
    private func scheduleFileLoop(_ player: AVAudioPlayerNode, file: AVAudioFile, volume: Float) {
        let format = file.processingFormat
        let frameCount = AVAudioFrameCount(file.length)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        do { try file.read(into: buffer); player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil); player.volume = volume; player.play() }
        catch { logger.error("Loop scheduling failed: \(error)") }
    }
    
    private func playProcedural(_ sound: Sound, volume: Float) {
        switch sound {
        case .peaceful: playPeacefulPad(volume: volume)
        case .rain: playRain(volume: volume)
        case .ocean: playOcean(volume: volume)
        case .forest: playForest(volume: volume)
        case .fire: playFire(volume: volume)
        case .whitenoise, .pinknoise, .brownnoise: playNoise(type: sound, volume: volume)
        default: break
        }
    }
    
    private func playPeacefulPad(volume: Float) {
        let ctx = engine.mainMixerNode; let format = ctx.outputFormat(forBus: 0)
        let sampleRate = format.sampleRate; let duration = 30.0; let frames = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames)) else { return }
        buffer.frameLength = frames
        let channels = Int(format.channelCount)
        for ch in 0..<channels { let data = buffer.floatChannelData![ch]; generatePeacefulPad(data: data, frames: frames, sampleRate: sampleRate, channel: ch) }
        playBuffer(buffer, volume: volume, loop: true)
    }
    
    private func generatePeacefulPad(data: UnsafeMutablePointer<Float>, frames: Int, sampleRate: Double, channel: Int) {
        let freqs = [130.81, 164.81, 196.00, 261.63]
        for i in 0..<Int(48000 * 30) {
            let t = Double(i) / 48000.0; var sample: Float = 0
            for (idx, freq) in [130.81, 164.81, 196.00, 261.63].enumerated() {
                let modFreq = Double([130.81, 164.81, 196.00, 261.63][idx]) * (1.0 + 0.002 * sin(2 * .pi * 0.02 * Double(i) / 48000.0))
                let phase = 2 * .pi * modFreq * Double(i) / 48000.0
                sample += 0.1 * Float(sin(phase) * (0.7 + 0.3 * sin(2 * .pi * 0.03 * Double(i) / 48000.0)))
            }
            let filterEnv = 0.5 + 0.5 * sin(2 * .pi * 0.01 * Double(i) / 48000.0)
            data[i] = Float(sample * (0.3 + 0.7 * filterEnv))
        }
    }
    
    private func playNoise(type: Sound, volume: Float) {
        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        let frames = AVAudioFrameCount(48000 * 10)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return }
        buffer.frameLength = frames
        let channels = Int(buffer.format.channelCount)
        for ch in 0..<channels {
            let data = buffer.floatChannelData![ch]
            switch type {
            case .whitenoise: generateWhiteNoise(data: data, frames: Int(buffer.frameLength))
            case .pinknoise: generatePinkNoise(data: buffer.floatChannelData![0], frames: Int(buffer.frameLength))
            case .brownnoise: generateBrownNoise(data: buffer.floatChannelData![0], frames: Int(buffer.frameLength))
            default: break
            }
        }
        playBuffer(buffer, volume: volume, loop: true)
    }
    
    private func generateWhiteNoise(data: UnsafeMutablePointer<Float>, frames: Int) { for i in 0..<frames { data[i] = Float.random(in: -1...1) * 0.3 } }
    private func generatePinkNoise(data: UnsafeMutablePointer<Float>, frames: Int) {
        var b0: Float = 0, b1: Float = 0, b2: Float = 0, b3: Float = 0, b4: Float = 0, b5: Float = 0, b6: Float = 0
        for i in 0..<frames {
            let white = Float.random(in: -1...1)
            b0 = 0.99886 * b0 + white * 0.0555179; b1 = 0.99332 * b1 + white * 0.0750759
            b2 = 0.96900 * b2 + white * 0.1538520; b3 = 0.86650 * b3 + white * 0.3104856
            b4 = 0.55000 * b4 + white * 0.5329522; b5 = -0.7616 * b5 - white * 0.0168980
            data[i] = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.1; b6 = white * 0.115926
        }
    }
    private func generateBrownNoise(data: UnsafeMutablePointer<Float>, frames: Int) { var lastOut: Float = 0; for i in 0..<frames { let white = Float.random(in: -1...1); let out = (lastOut + 0.02 * white) / 1.02; data[i] = out * 3.5; lastOut = out } }
    
    private func playSyntheticBell() { playSyntheticChord([523.25, 659.25, 783.99], duration: 1.5) }
    private func playSyntheticChord(_ frequencies: [Double], duration: Double) {
        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        let sampleRate = format.sampleRate; let frames = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return }
        buffer.frameLength = frames
        let channels = Int(format.channelCount)
        for ch in 0..<channels {
            let data = buffer.floatChannelData![ch]
            for i in 0..<Int(frames) {
                let t = Double(i) / 48000.0; var sample: Float = 0
                for freq in [523.25, 659.25, 783.99, 1046.50] { let envelope = exp(-t * 2.0); sample += Float(sin(2 * .pi * freq * t)) * Float(exp(-t * 1.5)) * 0.15 }
                data[i] = sample
            }
        }
        let player = AVAudioPlayerNode(); engine.attach(player); engine.connect(player, to: mixer, format: format)
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil); player.volume = 0.4; player.play()
    }
    
    func pauseAll() { ambientPlayer?.pause(); guidedPlayer?.pause() }
    func resumeAll() { ambientPlayer?.play(); guidedPlayer?.play() }
    func configureBackgroundAudio() { try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers]) }
}