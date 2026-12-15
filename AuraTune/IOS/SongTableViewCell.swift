import UIKit

// Reusable table-view cell that presents a song's artwork, details, and preview control.
class SongTableViewCell: UITableViewCell {

    // Storyboard outlets connected to the visible song information and play button.
    @IBOutlet weak var albumImageView: UIImageView!
    @IBOutlet weak var songTitleLabel: UILabel!
    @IBOutlet weak var artistNameLabel: UILabel!
    @IBOutlet weak var playButton: UIButton!

    // Stores the optional audio-preview URL for the song displayed in this cell.
    var previewURL: String?
    // Lets the view controller handle playback without putting audio logic in the cell.
    var onPlayTapped: (() -> Void)?

    // Called after the cell is loaded from its storyboard prototype.
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    // Forward the button tap to the callback configured by the view controller.
    @IBAction func playButtonTapped(_ sender: UIButton) {
        onPlayTapped?()
    }

    // Clear song-specific state so a reused cell does not keep the previous song's data.
    override func prepareForReuse() {
        super.prepareForReuse()
        onPlayTapped = nil
        previewURL = nil
        playButton.setTitle("Play", for: .normal)
    }
    // Update the button label when the preview starts or stops.
    func setPlayButtonTitle(_ title: String) {
        playButton.setTitle(title, for: .normal)
    }
}
