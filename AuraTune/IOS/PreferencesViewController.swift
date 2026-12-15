
import UIKit
import AVFoundation

// This view controller manages the user's voice input.
// It records audio through the device microphone, saves the recording
// temporarily, and sends the audio data to the ViewModel for transcription.

class PreferencesViewController: UIViewController {
    // The shared ViewModel carries weather and voice data forward to the mood and playlist screens.
    // Shared ViewModel containing the information collected during the app workflow.

    // AVAudioRecorder manages the recording of audio from the device microphone.
    
    // Stores the temporary location of the recorded audio file.
    
    // IBOutlet connections to the Record and Continue buttons in the storyboard.

    var viewModel: MusicRecommendationViewModel!

    // Keeps the active recorder available so the user can stop the current recording.
    private var audioRecorder: AVAudioRecorder?
    // Retains the temporary recording's URL so its audio data can be loaded for transcription.
    private var audioURL: URL?

    // Storyboard controls used to start/stop recording and continue after transcription succeeds.
    @IBOutlet weak var recordButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!

    // Called after the storyboard has loaded this screen and connected its outlets.
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    // Handles taps on the Record button.
    // If a recording is already in progress, it stops the recording and begins
    // transcription. Otherwise, it starts the recording process.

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

    // Configures the shared audio session for recording and playback.
    // Requests permission to access the microphone before starting the recording.
    // The permission callback runs asynchronously, so the UI-related work
    // is dispatched to the main thread.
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

    // Creates the audio file and configures the recording settings.
    // The recording is saved temporarily in MPEG-4 AAC format with a
    // sample rate of 44.1 kHz, one audio channel, and high audio quality.
    // Once the recorder is initialized, recording begins.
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

    // Loads the recorded audio file into memory as Data.
    // Sends the audio data to the ViewModel for transcription.
    // If transcription succeeds, the Continue button becomes available
    // so the user can proceed to the next screen.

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

    // Navigates to the mood detection screen after the user finishes
    // providing voice input.
    // Continue is enabled after a transcript is available; navigation then moves to the camera screen.
    @IBAction func continueTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "GoToCamera", sender: self)
    }
    // Passes the shared ViewModel to MoodDetectionViewController.
    // This allows the next screen to access the transcript and other
    // information collected earlier in the application.

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "GoToCamera",
           let destination = segue.destination as? MoodDetectionViewController {
            destination.viewModel = viewModel
        }
    }
}
