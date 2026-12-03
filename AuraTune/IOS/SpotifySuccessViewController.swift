import UIKit

class SpotifySuccessViewController: UIViewController {

    @IBOutlet weak var openSpotifyButton: UIButton!
    @IBOutlet weak var backToAuraTuneButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    @IBAction func openSpotifyTapped(_ sender: UIButton) {
        guard let url = spotifyPlaylistURL else {
            return
        }

        UIApplication.shared.open(url)

    }

    @IBAction func backToAuraTuneTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)

    }
    var spotifyPlaylistURL: URL?

}
