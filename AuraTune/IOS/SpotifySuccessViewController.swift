import UIKit

// Displays the confirmation screen after Spotify playlist creation succeeds.
// Receives the playlist URL from PlaylistViewController for opening in Spotify.
// Displays the confirmation screen after Spotify playlist creation succeeds.
// Receives the playlist URL from PlaylistViewController for opening in Spotify.
class SpotifySuccessViewController: UIViewController {

    @IBOutlet weak var openSpotifyButton: UIButton!
    @IBOutlet weak var backToAuraTuneButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    // Opens the playlist URL supplied during segue preparation; does nothing if no URL was passed.
    // Opens the playlist URL supplied during segue preparation; does nothing if no URL was passed.
    @IBAction func openSpotifyTapped(_ sender: UIButton) {
        guard let url = spotifyPlaylistURL else {
            return
        }

        UIApplication.shared.open(url)

    }

    // Returns to the previous AuraTune screen without restarting the recommendation workflow.
    // Returns to the previous AuraTune screen without restarting the recommendation workflow.
    @IBAction func backToAuraTuneTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)

    }
    // Set by PlaylistViewController when navigating to this success screen.
    // Set by PlaylistViewController when navigating to this success screen.
    var spotifyPlaylistURL: URL?

}
