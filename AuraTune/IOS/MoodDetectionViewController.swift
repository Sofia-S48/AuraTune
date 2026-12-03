//
//  MoodDetectionViewController.swift
//  AuraTune
//
//  Created by sofia Saldumbide on 2026-12-02.
//

import UIKit

class MoodDetectionViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var moodImageView: UIImageView!
    
    @IBOutlet weak var takePictureButton: UIButton!
    
    
    @IBOutlet weak var continueButton: UIButton!
    
    var capturedMoodImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        continueButton.isEnabled = false
        loadTestImage()
    }
    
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
    
    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
        if let image = info[.originalImage] as? UIImage {
            capturedMoodImage = image
            moodImageView.image = image
            continueButton.isEnabled = true
        }

        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    
    @IBAction func continueTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "showPlaylist", sender: self)
        
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showPlaylist",
           let destination = segue.destination as? PlaylistViewController {
            destination.moodImage = capturedMoodImage
        }
    }
    
    func loadTestImage() {
        if let image = UIImage(named: "WelcomeMusic") {
            capturedMoodImage = image
            moodImageView.image = image
            continueButton.isEnabled = true
        }
    }
    
    
    
}
