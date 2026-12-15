
import UIKit

// This view controller manages the mood detection stage of AuraTune.
// It allows the user to take a picture using the device camera and
// sends the image to the ViewModel for facial expression analysis.
class MoodDetectionViewController: UIViewController,
                                   UIImagePickerControllerDelegate,
                                   UINavigationControllerDelegate {

  // Displays the image captured by the user or the test image.

  // Stores the image selected or captured through the camera.
  
  // Shared ViewModel used to send image data to the facial recognition service
  // and store the detected emotion.                                

    // Storyboard outlets for the displayed image and the camera/continue controls.
    // Storyboard outlets for the displayed image and the camera/continue controls.
    @IBOutlet weak var moodImageView: UIImageView!
    @IBOutlet weak var takePictureButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!

    // Keeps the user's captured photo so it can also be passed to the playlist screen.
    // Keeps the user's captured photo so it can also be passed to the playlist screen.
    var capturedMoodImage: UIImage?
    // Same ViewModel instance received from PreferencesViewController; stores the detected emotion.
    // Same ViewModel instance received from PreferencesViewController; stores the detected emotion.
    var viewModel: MusicRecommendationViewModel!

      // Called when the screen loads.
    // Disables the Continue button until an image has been selected
    // and prepares the image view with the available test image.                               

    override func viewDidLoad() {
        super.viewDidLoad()

        continueButton.isEnabled = false
        loadTestImage()
    }
                                     
// Checks whether the device camera is available.
// If it is, configures and displays UIImagePickerController,
// allowing the user to capture a picture.
    @IBAction func takePictureTapped(_ sender: UIButton) {

        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            print("Camera is not available")
            return
        }

        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .camera
        imagePicker.allowsEditing = false

        present(imagePicker, animated: true)
    }

// Called after the user successfully captures an image.
// Retrieves the original image, displays it in the image view,
// stores it for later use, and starts the facial expression analysis.                                
    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {

        if let image = info[.originalImage] as? UIImage {
            capturedMoodImage = image
            moodImageView.image = image
            continueButton.isEnabled = true

            analyzeCapturedImage(image)
        }

        picker.dismiss(animated: true)
    }
                                     
// Called when the user cancels the camera.
// Dismisses the image picker and returns to the current screen
// without processing an image.
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }

// Converts the captured UIImage into JPEG data so it can be sent
// to the facial recognition API.
// The ViewModel processes the image asynchronously and stores the
// detected emotion when the request succeeds.                                
    private func analyzeCapturedImage(_ image: UIImage) {

        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("Could not convert image")
            return
        }

        Task {
            await viewModel.analyzeFace(imageData: imageData)

            if let emotion = viewModel.emotion {
                print("Detected emotion:", emotion)
                continueButton.isEnabled = true
            } else {
                print(viewModel.errorMessage ?? "Mood detection failed")
            }
        }
    }
// Navigates to the playlist results screen after the mood detection stage.
    // Proceeds to playlist generation after the mood-analysis step has been completed.
    // Proceeds to playlist generation after the mood-analysis step has been completed.
    @IBAction func continueTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "showPlaylist", sender: self)
    }
// Passes the captured image and shared ViewModel to PlaylistViewController.
// This keeps the user's information available when generating the playlist.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "showPlaylist",
           let destination = segue.destination as? PlaylistViewController {

            destination.moodImage = capturedMoodImage
            destination.viewModel = viewModel
        }
    }
// Loads the WelcomeMusic image from the application's asset catalog.
// This image is used as a visual placeholder for testing the screen.
// It is not automatically sent for facial expression analysis.
    func loadTestImage() {
        if let image = UIImage(named: "WelcomeMusic") {
            capturedMoodImage = image
            moodImageView.image = image
            // Test image is displayed, but not automatically analyzed.
        }
    }
}
