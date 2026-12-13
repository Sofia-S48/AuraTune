
import UIKit
import AVFoundation

class PreferencesViewController: UIViewController {

    var viewModel: MusicRecommendationViewModel!

    private var audioRecorder: AVAudioRecorder?
    private var audioURL: URL?

    @IBOutlet weak var recordButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        
    }

    @IBAction func recordButtonTapped(_ sender: UIButton) {

        if audioRecorder?.isRecording == true {
            audioRecorder?.stop()
            recordButton.backgroundColor = UIColor(
                red: 129.0/255.0,
                green: 151.0/255.0,
                blue: 128.0/255.0,
                alpha: 1.0
            )
            transcribeRecording()
        } else {
            startRecording()
        }
    }

    private func startRecording() {

        let audioSession = AVAudioSession.sharedInstance()

        do {
            try audioSession.setCategory(.playAndRecord, mode: .default)
            try audioSession.setActive(true)

            AVAudioApplication.requestRecordPermission { [weak self] granted in
                DispatchQueue.main.async {
                    guard let self = self else { return }

                    guard granted else {
                        print("Microphone permission denied")
                        return
                    }

                    self.beginRecording()
                }
            }
        } catch {
            print("Audio session error:", error)
        }
    }

    private func beginRecording() {

        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AuraTuneRecording.m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(
                url: fileURL,
                settings: settings
            )

            audioRecorder?.record()
            audioURL = fileURL

            recordButton.backgroundColor = UIColor(
                red: 82.0/255.0,
                green: 109.0/255.0,
                blue: 82.0/255.0,
                alpha: 1
            )

        } catch {
            print("Recording error:", error)
        }
    }

    private func transcribeRecording() {

        guard let audioURL = audioURL,
              let audioData = try? Data(contentsOf: audioURL) else {
            print("Could not load audio recording")
            return
        }

        Task {
            await viewModel.transcribeAudio(audioData: audioData)

            if let transcript = viewModel.transcript {
                print("Transcript:", transcript)
                continueButton.isEnabled = true
            } else {
                print(viewModel.errorMessage ?? "Transcription failed")
            }
        }
    }

    @IBAction func continueTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "GoToCamera", sender: self)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "GoToCamera",
           let destination = segue.destination as? MoodDetectionViewController {
            destination.viewModel = viewModel
        }
    }
}
